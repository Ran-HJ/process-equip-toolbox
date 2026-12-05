import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../utils/format_num.dart';
import '../utils/pump_math.dart';

class PumpPage extends StatefulWidget {
  const PumpPage({
    super.key,
    required this.network,
    this.designFlow,
    this.inputError,
  });

  final PipeNetwork? network;
  final double? designFlow;
  final String? inputError;

  @override
  State<PumpPage> createState() => _PumpPageState();
}

class _PumpPageState extends State<PumpPage> {
  final _curve = TextEditingController();
  final _static = TextEditingController(text: '0');
  final _device = TextEditingController(text: '0');
  final _reference = TextEditingController(text: '2');
  List<HeadPoint> _pump = [], _roots = [];
  List<List<HeadPoint>> _system = [];
  String? _error;
  double? _designHead;
  bool _example = false;

  @override
  void dispose() {
    for (final field in [_curve, _static, _device, _reference]) {
      field.dispose();
    }
    super.dispose();
  }

  void _clear() => setState(() {
    _error = null;
    _pump = [];
  });

  void _solve() {
    _clear();
    final pump = <HeadPoint>[];
    final staticHead = double.tryParse(_static.text);
    final device = double.tryParse(_device.text);
    final reference = double.tryParse(_reference.text);
    if ([
          staticHead,
          device,
          reference,
        ].any((x) => x == null || !x.isFinite || x < 0) ||
        reference == 0) {
      setState(() => _error = '请输入非负扬程、非负设备压降和正参考流量。');
      return;
    }
    for (final row in _curve.text.trim().split('\n')) {
      final values = row
          .trim()
          .split(RegExp(r'[,，\s]+'))
          .map(double.tryParse)
          .toList();
      if (values.length != 2 ||
          values.any((x) => x == null || !x.isFinite || x < 0)) {
        setState(() => _error = '每行输入两个非负数，依次为流量与扬程。');
        return;
      }
      final q = values[0]!, h = values[1]!;
      if (pump.isNotEmpty && (q <= pump.last.flow || h > pump.last.head)) {
        setState(() => _error = '流量须严格递增，扬程须单调不增。');
        return;
      }
      pump.add((flow: q, head: h));
    }
    if (pump.length < 2) {
      setState(() => _error = '至少输入两个泵曲线数据点。');
      return;
    }
    final network = _example
        ? const PipeNetwork(20, 10, 997, 0.001005, 0.05, 0)
        : widget.network;
    if (network == null) return;
    final design = _example
        ? 400 / (997 * 4180 * 3) * 60000
        : widget.designFlow;
    double head(double q) => network.head(q, staticHead!, device!, reference!);
    final boundaries = [network.flowAtRe(2300), network.flowAtRe(4000)];
    final maxFlow = math.max(pump.last.flow, design ?? 0);
    final cuts = [
      0.0,
      ...boundaries.where((q) => q > 0 && q < maxFlow),
      maxFlow,
    ];
    final curves = [
      for (var i = 1; i < cuts.length; i++)
        [
          for (var j = 0; j <= 40; j++)
            (() {
              final q =
                  cuts[i - 1] +
                  (cuts[i] - cuts[i - 1]) * (j.clamp(0.000001, 39.999999) / 40);
              return (flow: q, head: head(q));
            })(),
        ],
    ];
    final designHead = design == null ? null : head(design);
    if (curves.expand((c) => c).any((p) => !p.head.isFinite) ||
        designHead?.isFinite == false) {
      setState(() => _error = '管网扬程超出数值范围，请检查输入。');
      return;
    }
    setState(() {
      _pump = pump;
      _system = curves;
      _roots = findWorkingPoints(pump, head, boundaries);
      _designHead = designHead;
    });
  }

  @override
  Widget build(BuildContext context) {
    final network = _example
        ? const PipeNetwork(20, 10, 997, 0.001005, 0.05, 0)
        : widget.network;
    final design = _example
        ? 400 / (997 * 4180 * 3) * 60000
        : widget.designFlow;
    return Scaffold(
      appBar: AppBar(title: const Text('泵与管网工作点')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          if (network != null)
            Text(
              '${_example ? '示例管路' : '当前管路'} · 内径 ${network.diameter} mm · 长度 ${network.length} m'
              ' · 密度 ${network.density} kg/m³ · Σζ ${network.zeta}',
            ),
          if (network == null)
            Text('返回管道页补充参数后可计算当前管路。 ${widget.inputError ?? ''}'),
          if (design != null) Text('冷却水设计流量 ${formatNum(design)} L/min'),
          Wrap(
            children: [
              TextButton(
                onPressed: () {
                  _curve.text =
                      '0,8.1454324734\n2,6.1454324734\n4,4.1454324734';
                  _static.text = '0';
                  _device.text = '60';
                  _reference.text = '2';
                  _example = true;
                  _solve();
                },
                child: const Text('载入实验台泵工作点算例'),
              ),
              if (_example)
                TextButton(
                  onPressed: () {
                    _example = false;
                    _curve.clear();
                    _static.text = '0';
                    _device.text = '0';
                    _reference.text = '2';
                    _clear();
                  },
                  child: const Text('恢复当前管路'),
                ),
            ],
          ),
          if (_example) const Text('演示泵曲线。60 kPa 为 2 L/min 时的简化设备阻力。'),
          TextField(
            controller: _curve,
            minLines: 3,
            maxLines: 8,
            onChanged: (_) => _clear(),
            decoration: const InputDecoration(
              labelText: '泵数据（L/min, m）',
              hintText: '每行一组，例如 2,6',
            ),
          ),
          for (final field in [
            (_static, '静扬程（m）'),
            (_device, '参考流量下设备压降（kPa）'),
            (_reference, '设备参考流量（L/min）'),
          ])
            TextField(
              controller: field.$1,
              onChanged: (_) => _clear(),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(labelText: field.$2),
            ),
          const Text('设备压降按照流量平方缩放。工作点限于泵数据覆盖的流量区间。'),
          FilledButton(
            onPressed: network == null ? null : _solve,
            child: const Text('求工作点'),
          ),
          if (_error != null)
            Text(
              _error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          if (_pump.isNotEmpty) ...[
            const Text('蓝线：泵扬程　橙线：管网扬程　黑点：工作点'),
            SizedBox(
              height: 260,
              child: CustomPaint(painter: _CurvePlot(_pump, _system, _roots)),
            ),
            if (_designHead != null)
              Text('设计流量处管网扬程 ${formatNum(_designHead!)} m'),
            if (_roots.isEmpty) const Text('泵数据范围内无工作点'),
            for (final root in _roots)
              Text(
                '工作点 ${formatNum(root.flow)} L/min，扬程 ${formatNum(root.head)} m'
                '${design == null
                    ? ''
                    : root.flow >= design
                    ? '，达到设计流量'
                    : '，低于设计流量'}',
              ),
          ],
        ],
      ),
    );
  }
}

class _CurvePlot extends CustomPainter {
  _CurvePlot(this.pump, this.system, this.roots);
  final List<HeadPoint> pump, roots;
  final List<List<HeadPoint>> system;

  @override
  void paint(Canvas canvas, Size size) {
    final points = [...pump, ...system.expand((c) => c)];
    final maxX = points.map((p) => p.flow).reduce(math.max);
    final maxY = math.max(1e-9, points.map((p) => p.head).reduce(math.max));
    final box = Rect.fromLTRB(48, 12, size.width - 12, size.height - 36);
    Offset position(HeadPoint p) => Offset(
      box.left + p.flow / maxX * box.width,
      box.bottom - p.head / maxY * box.height,
    );
    void label(String value, Offset offset) {
      final text = TextPainter(
        text: TextSpan(
          text: value,
          style: const TextStyle(color: Colors.black87, fontSize: 11),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      text.paint(canvas, offset);
    }

    final axis = Paint()..color = Colors.black45;
    canvas.drawLine(box.topLeft, box.bottomLeft, axis);
    canvas.drawLine(box.bottomLeft, box.bottomRight, axis);
    label('H (m)', Offset(0, box.top));
    label('Q (L/min)', Offset(box.left, box.bottom + 18));
    for (var i = 0; i <= 4; i++) {
      label(
        formatNum(maxY * i / 4, 2),
        Offset(0, box.bottom - box.height * i / 4),
      );
      label(
        formatNum(maxX * i / 4, 2),
        Offset(box.left + box.width * i / 4 - 10, box.bottom),
      );
    }
    void line(List<HeadPoint> data, Color color) {
      final paint = Paint()
        ..color = color
        ..strokeWidth = 2;
      for (var i = 1; i < data.length; i++) {
        canvas.drawLine(position(data[i - 1]), position(data[i]), paint);
      }
    }

    line(pump, Colors.blue);
    for (final segment in system) {
      line(segment, Colors.deepOrange);
    }
    for (final point in roots) {
      canvas.drawCircle(position(point), 4, Paint()..color = Colors.black);
    }
  }

  @override
  bool shouldRepaint(covariant _CurvePlot oldDelegate) => true;
}
