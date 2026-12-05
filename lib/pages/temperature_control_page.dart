import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../utils/format_num.dart';
import '../utils/temperature_control.dart';

class TemperatureControlPage extends StatefulWidget {
  const TemperatureControlPage({super.key});

  @override
  State<TemperatureControlPage> createState() => _TemperatureControlPageState();
}

class _TemperatureControlPageState extends State<TemperatureControlPage> {
  var _load = 50.0;
  late var _open = simulateTemperature(_load, closedLoop: false);
  late var _closed = simulateTemperature(_load, closedLoop: true);

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('温度闭环仿真')),
    body: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          '载冷剂槽初始温度与设定值均为 −4 ℃，蒸发温度固定为 −10 ℃。'
          '开环保持初始加热功率，PI 调节 0–500 W 加热器。仿真时长 240 min，步长 1 s。',
        ),
        const SizedBox(height: 12),
        DropdownButton<double>(
          value: _load,
          items: const [
            DropdownMenuItem(value: 50, child: Text('+50 W 负荷阶跃')),
            DropdownMenuItem(value: 300, child: Text('+300 W 过载阶跃')),
          ],
          onChanged: (value) {
            if (value == null) return;
            setState(() {
              _load = value;
              _open = simulateTemperature(value, closedLoop: false);
              _closed = simulateTemperature(value, closedLoop: true);
            });
          },
        ),
        const Text(
          '调节时间按首次进入并保持在设定值 ±0.1 ℃ 内的时间计。'
          '稳态偏差以末 600 个温度采样的平均值减设定值估计。',
        ),
        for (final entry in [('开环', _open), ('PI 控制', _closed)])
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    entry.$1,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Text(
                    '调节时间 ${entry.$2.settlingSeconds == null ? '观察窗内未调节' : '${entry.$2.settlingSeconds} s'}',
                  ),
                  Text('稳态偏差 ${formatNum(entry.$2.lateError)} ℃'),
                  Text(
                    '累计饱和 ${entry.$2.saturation.fold(0, (sum, interval) => sum + interval.end - interval.start)} s',
                  ),
                  if (entry.$2.saturation.isNotEmpty)
                    ExpansionTile(
                      title: Text('饱和时段（${entry.$2.saturation.length} 段）'),
                      children: [
                        Text(
                          entry.$2.saturation
                              .map((s) => '[${s.start}, ${s.end}) s')
                              .join('　'),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        const Text('蓝线：开环　橙线：PI　灰线：设定值或加热功率限值'),
        const Text('载冷剂槽温度（℃）'),
        SizedBox(
          height: 200,
          child: CustomPaint(
            painter: _ResponsePlot(_open.temperature, _closed.temperature, [
              temperatureTarget,
            ]),
          ),
        ),
        const Text('加热功率（W）'),
        SizedBox(
          height: 200,
          child: CustomPaint(
            painter: _ResponsePlot(_open.power, _closed.power, [0, 500]),
          ),
        ),
      ],
    ),
  );
}

class _ResponsePlot extends CustomPainter {
  _ResponsePlot(this.open, this.closed, this.guides);
  final List<double> open, closed, guides;

  @override
  void paint(Canvas canvas, Size size) {
    final values = [...open, ...closed, ...guides];
    final lo = values.reduce(math.min), hi = values.reduce(math.max);
    final rect = Rect.fromLTRB(38, 10, size.width - 28, size.height - 26);
    double y(double value) =>
        rect.bottom - (value - lo) / (hi - lo) * rect.height;
    void label(String value, Offset position) {
      final painter = TextPainter(
        text: TextSpan(
          text: value,
          style: const TextStyle(color: Colors.black87, fontSize: 11),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      painter.paint(canvas, position);
    }

    final gray = Paint()..color = Colors.black38;
    for (final value in guides) {
      canvas.drawLine(
        Offset(rect.left, y(value)),
        Offset(rect.right, y(value)),
        gray,
      );
    }
    for (var i = 0; i <= 4; i++) {
      label(
        formatNum(lo + (hi - lo) * i / 4, 1),
        Offset(0, rect.bottom - rect.height * i / 4 - 5),
      );
      label(
        '${60 * i}',
        Offset(rect.left + rect.width * i / 4 - 6, rect.bottom + 5),
      );
    }
    label('min', Offset(rect.right + 7, rect.bottom + 5));
    void draw(List<double> series, Color color) {
      final path = Path()..moveTo(rect.left, y(series.first));
      for (var i = 1; i < series.length; i++) {
        path.lineTo(
          rect.left + rect.width * i / temperatureRunSeconds,
          y(series[i]),
        );
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );
    }

    draw(open, Colors.blue);
    draw(closed, Colors.deepOrange);
  }

  @override
  bool shouldRepaint(covariant _ResponsePlot oldDelegate) =>
      oldDelegate.closed != closed;
}
