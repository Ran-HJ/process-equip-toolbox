import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_colors.dart';
import '../data/fitting_data.dart';
import '../services/history_service.dart';
import '../services/pipe_demo.dart';
import '../utils/flow_math.dart';
import '../utils/format_num.dart';
import 'cooling_water_page.dart';
import 'pump_page.dart';
import '../utils/pump_math.dart';

/// 管道压降 Tab（PRD §3.4）
/// 主输入 + 高级选项（管件数量→Σζ 或手输）+ 结果卡片
class PipePage extends StatefulWidget {
  const PipePage({super.key});

  @override
  State<PipePage> createState() => _PipePageState();
}

class _PipePageState extends State<PipePage> {
  int _resultRevision = 0;
  double? _coolingDesignFlow;

  Future<void> _openCoolingWater() async {
    final input = await Navigator.of(context).push<({double flowM3h, double density})>(
      MaterialPageRoute(builder: (_) => const CoolingWaterPage()),
    );
    if (!mounted || input == null) return;
    setState(() {
      _useFlow = true;
      _coolingDesignFlow = input.flowM3h * (1000 / 60);
      _qCtrl.text = input.flowM3h.toString();
      _rhoCtrl.text = input.density.toString();
      _resultRevision++;
    });
  }
  /// 输入模式：流速 v 或 流量 Q（二选一）
  bool _useFlow = false;

  // ---- 主输入控制器 ----
  final _dCtrl = TextEditingController(); // 内径 d（mm）
  final _lCtrl = TextEditingController(); // 管长 L（m）
  final _vCtrl = TextEditingController(); // 流速 v（m/s）
  final _qCtrl = TextEditingController(); // 流量 Q（m³/h）
  final _rhoCtrl = TextEditingController(text: '998'); // 密度 ρ（kg/m³）
  final _muCtrl = TextEditingController(text: '0.001005'); // 动力粘度 μ（Pa·s）
  final _epsCtrl = TextEditingController(text: '0.05'); // 粗糙度 ε（mm）

  // ---- 高级选项：管件数量控制器（与 ζ 表一一对应）----
  late final List<TextEditingController> _fittingCtrls = [
    for (final _ in fittingZetaTable) TextEditingController(),
  ];
  final _manualZetaCtrl = TextEditingController(); // 手输总 Σζ（可空）

  @override
  void dispose() {
    _dCtrl.dispose();
    _lCtrl.dispose();
    _vCtrl.dispose();
    _qCtrl.dispose();
    _rhoCtrl.dispose();
    _muCtrl.dispose();
    _epsCtrl.dispose();
    for (final c in _fittingCtrls) {
      c.dispose();
    }
    _manualZetaCtrl.dispose();
    super.dispose();
  }

  double? _parse(TextEditingController c) => double.tryParse(c.text.trim());

  void _openPump() {
    final error = _validate(requireFlow: false);
    Navigator.of(context).push<void>(MaterialPageRoute(
      builder: (_) => PumpPage(
        inputError: error,
        network: error != null ? null : PipeNetwork(
          _parse(_dCtrl)!, _parse(_lCtrl)!, _parse(_rhoCtrl)!,
          _parse(_muCtrl)!, _parse(_epsCtrl)!,
          _parse(_manualZetaCtrl) ?? _autoSumZeta,
        ),
        designFlow: _coolingDesignFlow,
      ),
    ));
  }

  /// 自动累加的 Σζ
  double get _autoSumZeta {
    var sum = 0.0;
    for (var i = 0; i < fittingZetaTable.length; i++) {
      final n = int.tryParse(_fittingCtrls[i].text.trim());
      sum += fittingZetaTable[i].zeta * (n ?? 0);
    }
    return sum;
  }

  /// 输入合法校验
  String? _validate({bool requireFlow = true}) {
    final d = _parse(_dCtrl);
    final l = _parse(_lCtrl);
    final v = _parse(_vCtrl);
    final q = _parse(_qCtrl);
    final rho = _parse(_rhoCtrl);
    final mu = _parse(_muCtrl);
    final eps = _parse(_epsCtrl);

    if (d == null || !d.isFinite || d <= 0) return '内径 d 需为正数';
    if (l == null || !l.isFinite || l <= 0) return '管长 L 需为正数';
    if (requireFlow && _useFlow) {
      if (q == null || q <= 0) return '流量 Q 需为正数';
    } else if (requireFlow) {
      if (v == null || v <= 0) return '流速 v 需为正数';
    }
    if (rho == null || !rho.isFinite || rho <= 0) return '密度 ρ 需为正数';
    if (mu == null || !mu.isFinite || mu <= 0) return '动力粘度 μ 需为正数';
    if (eps == null || !eps.isFinite || eps < 0) return '粗糙度 ε 需 ≥ 0';

    // 管件数量：必须是非负整数
    for (var i = 0; i < fittingZetaTable.length; i++) {
      final t = _fittingCtrls[i].text.trim();
      if (t.isEmpty) continue;
      final n = int.tryParse(t);
      if (n == null || n < 0) return '「${fittingZetaTable[i].name}」数量需为非负整数';
    }

    // 手输 Σζ
    final mt = _manualZetaCtrl.text.trim();
    if (mt.isNotEmpty) {
      final z = double.tryParse(mt);
      if (z == null || !z.isFinite || z < 0) return '总 Σζ 需 ≥ 0';
    }
    return null;
  }

  /// 计算（校验失败返回 null 并提示）
  PipeFlowResult? _compute() {
    final err = _validate();
    if (err != null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(err)));
      return null;
    }

    // 管件数量表（只收集非空）
    final counts = <String, int>{};
    for (var i = 0; i < fittingZetaTable.length; i++) {
      final n = int.tryParse(_fittingCtrls[i].text.trim());
      if (n != null && n > 0) {
        counts[fittingZetaTable[i].name] = n;
      }
    }

    // 手动 Σζ 覆盖（非空时生效）
    final manualZeta = _parse(_manualZetaCtrl);

    return calcPipeFlow(
      dMm: _parse(_dCtrl)!,
      lM: _parse(_lCtrl)!,
      velocity: _useFlow ? null : _parse(_vCtrl),
      flowM3h: _useFlow ? _parse(_qCtrl) : null,
      rho: _parse(_rhoCtrl)!,
      mu: _parse(_muCtrl)!,
      epsilonMm: _parse(_epsCtrl)!,
      fittingCounts: counts,
      sumZetaOverride: manualZeta,
    );
  }

  /// 计算书文本（复制/保存共用）
  String? _buildDetailText(PipeFlowResult r) {
    return '【过控工程工具箱】管道压降计算\n'
        'd=${formatNum(_parse(_dCtrl)!)}mm  L=${formatNum(_parse(_lCtrl)!)}m  '
        '${_useFlow ? 'Q=${formatNum(_parse(_qCtrl)!)}m³/h' : 'v=${formatNum(_parse(_vCtrl)!)}m/s'}  '
        'ρ=${formatNum(_parse(_rhoCtrl)!)}kg/m³  μ=${formatNum(_parse(_muCtrl)!)}Pa·s  ε=${formatNum(_parse(_epsCtrl)!)}mm\n'
        'Re=${formatNum(r.reynolds, 0)}（${r.regimeName}）  λ=${formatNum(r.lambda)}  Σζ=${formatNum(r.sumZeta)}\n'
        'Δp=${formatNum(r.pressureDropPa, 1)}Pa（${formatNum(r.pressureDropKPa, 3)}kPa）';
  }

  /// 保存到历史（PRD §3.5）
  Future<void> _saveToHistory() async {
    final r = _compute();
    if (r == null) return;
    await HistoryService.instance.add(HistoryEntry(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      type: '管道',
      summary: 'Re=${formatNum(r.reynolds, 0)} ${r.regimeName} Δp=${formatNum(r.pressureDropKPa, 2)}kPa',
      detail: _buildDetailText(r)!,
      time: DateTime.now(),
    ));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('已保存到历史'), duration: Duration(seconds: 1)),
    );
  }

  Future<void> _copyResult() async {
    final r = _compute();
    if (r == null) return;
    final text = _buildDetailText(r);
    await Clipboard.setData(ClipboardData(text: text!));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('结果已复制'), duration: Duration(seconds: 1)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('管道压降')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // ---- 主输入 ----
          OutlinedButton(
            onPressed: _openCoolingWater,
            child: const Text('冷却水流量与热平衡'),
          ),
          OutlinedButton(
            onPressed: _openPump,
            child: const Text('泵与管网工作点'),
          ),
          if (pipeDemoAvailable)
            OutlinedButton.icon(
              onPressed: openPipeDemo,
              icon: const Icon(Icons.compare_arrows),
              label: const Text('演示：对照三种管道压降'),
            ),
          _buildSection(
            '管道参数',
            children: [
              _buildNumberField(_dCtrl, '内径 d（mm）', '如 50'),
              _buildNumberField(_lCtrl, '管长 L（m）', '如 100'),
              // 流速 / 流量二选一
              Row(
                children: [
                  const SizedBox(
                    width: 80,
                    child: Text('流动参数',
                        style: TextStyle(color: AppColors.textSub, fontSize: 14)),
                  ),
                  Expanded(
                    child: SegmentedButton<bool>(
                      segments: const [
                        ButtonSegment(value: false, label: Text('流速 v')),
                        ButtonSegment(value: true, label: Text('流量 Q')),
                      ],
                      selected: {_useFlow},
                      onSelectionChanged: (s) =>
                          setState(() => _useFlow = s.first),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _buildNumberField(
                _useFlow ? _qCtrl : _vCtrl,
                _useFlow ? '流量 Q（m³/h）' : '流速 v（m/s）',
                _useFlow ? '如 10.6' : '如 1.5',
              ),
              _buildNumberField(_rhoCtrl, '密度 ρ（kg/m³）', '默认水 998'),
              _buildNumberField(_muCtrl, '动力粘度 μ（Pa·s）', '默认 20℃ 水 0.001005'),
              _buildNumberField(_epsCtrl, '粗糙度 ε（mm）', '默认新钢管 0.05'),
            ],
          ),
          const SizedBox(height: 16),

          // ---- 高级选项：局部阻力（默认折叠）----
          Card(
            elevation: 0,
            color: AppColors.card,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            clipBehavior: Clip.antiAlias,
            child: ExpansionTile(
              leading: const Icon(Icons.tune, color: AppColors.primary),
              title: const Text('高级选项 · 局部阻力',
                  style: TextStyle(fontWeight: FontWeight.w600)),
              subtitle: const Text('管件数量自动累加 Σζ，或直接手输',
                  style: TextStyle(fontSize: 12, color: AppColors.textSub)),
              childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              expandedCrossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var i = 0; i < fittingZetaTable.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${fittingZetaTable[i].name}  ζ=${fittingZetaTable[i].zeta}',
                            style: const TextStyle(fontSize: 14),
                          ),
                        ),
                        SizedBox(
                          width: 80,
                          child: TextField(
                            controller: _fittingCtrls[i],
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            textAlign: TextAlign.center,
                            // 输入后刷新 Σζ 自动累加显示
                            onChanged: (_) => setState(() {}),
                            decoration: const InputDecoration(
                              labelText: '数量',
                              isDense: true,
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 8),
                Text(
                  'Σζ（自动累加）= ${formatNum(_autoSumZeta)}',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 12),
                _buildNumberField(_manualZetaCtrl, '或直接输入总 Σζ（可选）',
                    '留空则用上方自动累加'),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // ---- 结果卡片 ----
          _buildSection(
            '计算结果',
            children: [
              _ResultCard(key: ValueKey(_resultRevision), onCompute: _compute),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _copyResult,
                      icon: const Icon(Icons.copy, size: 18),
                      label: const Text('复制结果'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _saveToHistory,
                      icon: const Icon(Icons.bookmark_add_outlined, size: 18),
                      label: const Text('保存到历史'),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildSection(String title, {required List<Widget> children}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: AppColors.textMain,
          ),
        ),
        const SizedBox(height: 8),
        Card(
          elevation: 0,
          color: AppColors.card,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(children: children),
          ),
        ),
      ],
    );
  }

  Widget _buildNumberField(
    TextEditingController ctrl,
    String label,
    String hint,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: ctrl,
        keyboardType:
            const TextInputType.numberWithOptions(decimal: true, signed: true),
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp(r'[0-9.\-]')),
        ],
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
    );
  }
}

/// 结果卡片：v（若输流量）/ Re / 流态 / λ / Σζ / Δp
class _ResultCard extends StatefulWidget {
  const _ResultCard({super.key, required this.onCompute});

  final PipeFlowResult? Function() onCompute;

  @override
  State<_ResultCard> createState() => _ResultCardState();
}

class _ResultCardState extends State<_ResultCard> {
  PipeFlowResult? _result;

  /// 点击卡片才计算（避免 build 期间调用 SnackBar）
  void _calculate() {
    setState(() => _result = widget.onCompute());
  }

  @override
  Widget build(BuildContext context) {
    final r = _result;
    return GestureDetector(
      onTap: _calculate,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.resultBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.primary.withValues(alpha: 0.5)),
        ),
        child: r == null
            ? const Center(
                child: Text('填写完整输入后，点击此处计算结果',
                    style: TextStyle(color: AppColors.textSub)),
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _resultLine(
                      '流速 v', '${formatNum(r.velocity)} m/s'),
                  const SizedBox(height: 8),
                  _resultLine(
                      '雷诺数 Re', formatNum(r.reynolds, 0)),
                  const SizedBox(height: 8),
                  _resultLine('流态', r.regimeName),
                  const SizedBox(height: 8),
                  _resultLine('摩擦系数 λ', formatNum(r.lambda)),
                  const SizedBox(height: 8),
                  _resultLine('局部阻力 Σζ', formatNum(r.sumZeta)),
                  const SizedBox(height: 8),
                  _resultLine('总压降 Δp',
                      '${formatNum(r.pressureDropPa, 1)} Pa（${formatNum(r.pressureDropKPa, 3)} kPa）'),
                  if (r.regime == FlowRegime.transition)
                    const Padding(
                      padding: EdgeInsets.only(top: 8),
                      child: Text(
                        '⚠ 过渡流（2300≤Re≤4000）：λ≈0.03 为工程近似值',
                        style: TextStyle(fontSize: 12, color: AppColors.error),
                      ),
                    ),
                ],
              ),
      ),
    );
  }

  Widget _resultLine(String label, String value) {
    return Row(
      children: [
        Text(label,
            style: const TextStyle(fontSize: 14, color: AppColors.textSub)),
        const Spacer(),
        Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.textMain,
          ),
        ),
      ],
    );
  }
}
