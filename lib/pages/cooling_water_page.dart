import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../utils/cooling_water_math.dart';
import '../utils/format_num.dart';

class CoolingWaterPage extends StatefulWidget {
  const CoolingWaterPage({super.key});

  @override
  State<CoolingWaterPage> createState() => _CoolingWaterPageState();
}

class _CoolingWaterPageState extends State<CoolingWaterPage> {
  final _fields = List.generate(6, (_) => TextEditingController());
  final _form = GlobalKey<FormState>();
  ({double flowM3h, double? waterDutyW, double? deviationPercent})? _result;
  bool _outOfRange = false;

  @override
  void dispose() {
    for (final field in _fields) {
      field.dispose();
    }
    super.dispose();
  }

  void _calculate() {
    if (!_form.currentState!.validate()) return;
    final values = _fields.map((field) => double.tryParse(field.text)).toList();
    setState(() {
      _result = calcCoolingWater(
        dutyW: values[0]!,
        inletC: values[1]!,
        outletC: values[2]!,
        density: values[3]!,
        specificHeat: values[4]!,
        measuredLMin: values[5],
      );
      _outOfRange = _result == null;
    });
  }

  @override
  Widget build(BuildContext context) {
    const labels = [
      '参考热负荷（W）',
      '进水温度（℃）',
      '出水温度（℃）',
      '水密度（kg/m³）',
      '定压比热容（J/(kg·K)）',
      '实测流量（L/min，可选）',
    ];
    final result = _result;
    return Scaffold(
      appBar: AppBar(title: const Text('冷却水流量与热平衡')),
      body: Form(
        key: _form,
        onChanged: () => setState(() {
          _result = null;
          _outOfRange = false;
        }),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('水侧吸热量 = ρ × 体积流量 × cₚ × 温升。输入实测流量可核对水侧量热与参考热负荷的偏差。'),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: () {
                    // 制冷实验台冷凝水侧设计工况，流量读数为示例输入。
                    const example = ['400', '25', '28', '997', '4180', '1.92'];
                    for (var i = 0; i < example.length; i++) {
                      _fields[i].text = example[i];
                    }
                    _calculate();
                  },
                  child: const Text('载入冷凝冷却水算例'),
                ),
              ),
              for (var i = 0; i < labels.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: TextFormField(
                    controller: _fields[i],
                    decoration: InputDecoration(labelText: labels[i]),
                    keyboardType: TextInputType.numberWithOptions(
                      decimal: true,
                      signed: i == 1 || i == 2,
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(
                        RegExp(i == 1 || i == 2 ? r'[0-9.\-]' : r'[0-9.]'),
                      ),
                    ],
                    validator: (text) {
                      if (i == 5 && (text ?? '').isEmpty) return null;
                      final value = double.tryParse(text ?? '');
                      if (value == null || !value.isFinite) return '请输入有效数值';
                      if ((i == 0 || i == 3 || i == 4) && value <= 0) {
                        return '请输入大于零的数值';
                      }
                      if (i == 2 &&
                          value <=
                              (double.tryParse(_fields[1].text) ?? value)) {
                        return '出水温度应高于进水温度';
                      }
                      return null;
                    },
                  ),
                ),
              FilledButton(onPressed: _calculate, child: const Text('计算')),
              if (_outOfRange) const Text('计算值超出数值范围，请检查输入。'),
              if (result != null) ...[
                Text(
                  '所需流量 ${formatNum(result.flowM3h * 1000 / 60)} L/min'
                  '（${formatNum(result.flowM3h)} m³/h）',
                ),
                if (result.waterDutyW != null)
                  Text(
                    '水侧吸热量 ${formatNum(result.waterDutyW!)} W'
                    '，相对参考热负荷偏差 ${formatNum(result.deviationPercent!)}%',
                  ),
                OutlinedButton(
                  onPressed: () => Navigator.pop(context, (
                    flowM3h: result.flowM3h,
                    density: double.parse(_fields[3].text),
                  )),
                  child: const Text('将所需流量带入管道页'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
