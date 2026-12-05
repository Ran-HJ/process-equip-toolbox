import 'package:flutter/material.dart';

import '../services/download_service.dart';
import '../utils/cooling_loop_case.dart';
import '../utils/format_num.dart';

class CoolingLoopPage extends StatefulWidget {
  const CoolingLoopPage({super.key});

  @override
  State<CoolingLoopPage> createState() => _CoolingLoopPageState();
}

class _CoolingLoopPageState extends State<CoolingLoopPage> {
  final _load = TextEditingController(text: '450');

  @override
  void dispose() {
    _load.dispose();
    super.dispose();
  }

  Widget _scenario(String title, double watts) {
    final flow = CoolingLoopCase.requiredFlow(watts);
    final margin = CoolingLoopCase.workingPoint.flow - flow;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            Text('热负荷 ${formatNum(watts)} W · 所需流量 ${formatNum(flow)} L/min'),
            Text(
              '流量余量 ${formatNum(margin)} L/min · '
              '${CoolingLoopCase.meetsDemand(watts) ? '满足流量需求' : '工作流量不足'}',
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final watts = double.tryParse(_load.text);
    final valid =
        watts != null &&
        watts.isFinite &&
        watts > CoolingLoopCase.baselineWatts &&
        (watts * 3600).isFinite;
    final point = CoolingLoopCase.workingPoint;
    return Scaffold(
      appBar: AppBar(title: const Text('冷却水回路设计')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 840),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(
                '制冷实验台冷却水回路设计',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const Text('进水 25 ℃、出水 28 ℃。保持泵曲线和管网参数固定，比较热负荷变化对流量需求的影响。'),
              const SizedBox(height: 16),
              Text(
                '热负荷上限 ${formatNum(CoolingLoopCase.limitWatts)} W',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              Text(
                '泵工作点 ${formatNum(point.flow)} L/min · ${formatNum(point.head)} m',
              ),
              const SizedBox(height: 16),
              _scenario('基准工况', CoolingLoopCase.baselineWatts),
              const SizedBox(height: 12),
              TextField(
                controller: _load,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: '增负荷工况（W）',
                  errorText: valid ? null : '请输入大于 400 W 的有效热负荷',
                ),
                onChanged: (_) => setState(() {}),
              ),
              if (valid) _scenario('增负荷工况', watts),
              const SizedBox(height: 16),
              const Text('所需流量随热负荷线性增加。临界负荷由工作流量代入水侧显热平衡得到。'),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: valid
                    ? () {
                        downloadTextFile(
                          '冷却水回路设计计算书.txt',
                          CoolingLoopCase.report(watts),
                        );
                      }
                    : null,
                icon: const Icon(Icons.download_outlined),
                label: const Text('导出计算书（TXT）'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
