import 'package:flutter/material.dart';

import '../app_colors.dart';
import '../main.dart';
import '../services/history_service.dart';
import 'temperature_control_page.dart';
import 'cooling_loop_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({
    super.key,
    required this.onNavigate,
    required this.onCoolingWater,
    required this.onPump,
    required this.english,
    required this.onLanguage,
  });

  /// 点击卡片时切换底部 Tab（由 MainShell 传入）
  final ValueChanged<int> onNavigate;
  final VoidCallback onCoolingWater;
  final VoidCallback onPump;
  final bool english;
  final VoidCallback onLanguage;

  @override
  Widget build(BuildContext context) {
    String t(String zh, String en) => english ? en : zh;
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, viewport) {
            final wide = viewport.maxWidth >= 820;
            final margin = viewport.maxWidth > 1220
                ? (viewport.maxWidth - 1160) / 2
                : wide
                ? 32.0
                : 16.0;
            void openSimulation() => Navigator.of(context).push<void>(
              MaterialPageRoute(builder: (_) => const TemperatureControlPage()),
            );
            final heroText = Padding(
              padding: EdgeInsets.all(wide ? 48 : 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    t('过控工程工具箱', 'Process Equip Toolbox'),
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    t('工程计算与\n过程控制仿真', 'Engineering &\nProcess Control'),
                    style: TextStyle(
                      color: AppColors.textMain,
                      fontWeight: FontWeight.w800,
                      fontSize: wide ? 44 : 32,
                      height: 1.14,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    t(
                      '从冷却水热平衡、泵与管网，到温度闭环响应。',
                      'Heat balance, pump operating points, and temperature control.',
                    ),
                    style: const TextStyle(
                      fontSize: 16,
                      height: 1.6,
                      color: AppColors.textSub,
                    ),
                  ),
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    onPressed: openSimulation,
                    icon: const Icon(Icons.show_chart_rounded),
                    label: Text(t('温度闭环仿真', 'Temperature simulation')),
                  ),
                ],
              ),
            );
            final heroImage = Image.asset(
              'assets/heat-exchanger.jpg',
              fit: BoxFit.cover,
              alignment: Alignment.center,
              excludeFromSemantics: true,
            );
            return ListView(
              padding: EdgeInsets.fromLTRB(margin, 24, margin, 32),
              children: [
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: onLanguage,
                    icon: const Icon(Icons.language),
                    label: Text(t('English', '简体中文')),
                  ),
                ),
                if (english)
                  const Padding(
                    padding: EdgeInsets.only(bottom: 10),
                    child: Text(
                      'Home and navigation in English · Calculator forms in Chinese.',
                    ),
                  ),
                ClipRRect(
                  borderRadius: BorderRadius.circular(28),
                  child: ColoredBox(
                    color: const Color(0xffeaf2ff),
                    child: wide
                        ? Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Expanded(flex: 9, child: heroText),
                              Expanded(
                                flex: 11,
                                child: SizedBox(height: 340, child: heroImage),
                              ),
                            ],
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              heroText,
                              SizedBox(height: 185, child: heroImage),
                            ],
                          ),
                  ),
                ),
                const SizedBox(height: 32),
                _EntryCard(
                  icon: Icons.science_outlined,
                  title: t(
                    '制冷实验台冷却水回路设计',
                    'Refrigeration test-rig cooling loop',
                  ),
                  subtitle: t(
                    '对比热负荷、核对临界流量并导出计算书',
                    'Compare loads, find the duty limit, and export the calculation',
                  ),
                  onTap: () => Navigator.of(context).push<void>(
                    MaterialPageRoute(builder: (_) => const CoolingLoopPage()),
                  ),
                ),
                const SizedBox(height: 24),
                _SectionTitle(t('冷却水与管路', 'Cooling-water workflow')),
                _ToolGroup(
                  wide: wide,
                  children: [
                    _EntryCard(
                      icon: Icons.thermostat_outlined,
                      title: t('冷却水热平衡', 'Cooling-water balance'),
                      subtitle: t('由热负荷反算设计流量', 'Size flow from heat load'),
                      onTap: onCoolingWater,
                    ),
                    _EntryCard(
                      icon: Icons.water_drop_outlined,
                      title: t('管道压降', 'Pipe pressure loss'),
                      subtitle: t(
                        '沿程阻力与管件局部损失',
                        'Pipe friction and fitting losses',
                      ),
                      onTap: () => onNavigate(MainShell.pipeIndex),
                    ),
                    _EntryCard(
                      icon: Icons.multiline_chart_rounded,
                      title: t('泵与管网工作点', 'Pump operating point'),
                      subtitle: t(
                        '求泵曲线与管网曲线交点',
                        'Intersect pump and system curves',
                      ),
                      onTap: onPump,
                    ),
                  ],
                ),
                const SizedBox(height: 28),
                _SectionTitle(t('基础工具', 'Engineering tools')),
                _ToolGroup(
                  wide: wide,
                  children: [
                    _EntryCard(
                      icon: Icons.swap_horiz,
                      title: t('单位换算', 'Unit conversion'),
                      subtitle: t('常用工程单位', 'Common engineering units'),
                      onTap: () => onNavigate(MainShell.convertIndex),
                    ),
                    _EntryCard(
                      icon: Icons.straighten,
                      title: t('壁厚计算', 'Wall thickness'),
                      subtitle: t(
                        'GB150 许用应力与厚度校核',
                        'GB150 stress and thickness checks',
                      ),
                      onTap: () => onNavigate(MainShell.thicknessIndex),
                    ),
                    _EntryCard(
                      icon: Icons.history,
                      title: t('计算历史', 'Calculation history'),
                      subtitle: t('查看记录与导出文本', 'Review and export records'),
                      onTap: () => onNavigate(MainShell.historyIndex),
                    ),
                  ],
                ),
                const SizedBox(height: 32),

                // ---- 底部：最近计算记录（最近 5 条，PRD §3.1）----
                Text(
                  t('最近计算', 'Recent calculations'),
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textMain,
                  ),
                ),
                const SizedBox(height: 12),
                ListenableBuilder(
                  listenable: HistoryService.instance,
                  builder: (context, _) {
                    final recent = HistoryService.instance.recent(5);
                    if (recent.isEmpty) {
                      return Card(
                        elevation: 0,
                        color: AppColors.card,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Padding(
                          padding: EdgeInsets.all(20),
                          child: Text(
                            t(
                              '暂无计算记录，完成一次计算后会自动出现在这里～',
                              'Saved calculations appear here.',
                            ),
                            textAlign: TextAlign.center,
                            style: TextStyle(color: AppColors.textSub),
                          ),
                        ),
                      );
                    }
                    return Column(
                      children: [
                        for (final e in recent)
                          Card(
                            elevation: 0,
                            color: AppColors.card,
                            margin: const EdgeInsets.only(bottom: 8),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(12),
                              onTap: () => onNavigate(MainShell.historyIndex),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 10,
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.resultBg,
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        e.type,
                                        style: const TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.primary,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        e.summary,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 13,
                                          color: AppColors.textMain,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      e.timeLabel,
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: AppColors.textSub,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);
  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Text(title, style: Theme.of(context).textTheme.headlineSmall),
  );
}

class _ToolGroup extends StatelessWidget {
  const _ToolGroup({required this.wide, required this.children});
  final bool wide;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => wide
      ? Row(children: [for (final item in children) Expanded(child: item)])
      : Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children,
        );
}

/// 首页功能入口卡片
class _EntryCard extends StatelessWidget {
  const _EntryCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: AppColors.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: Color(0xffdce3ef)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.resultBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: AppColors.primary, size: 26),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textMain,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textSub,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: AppColors.textSub),
            ],
          ),
        ),
      ),
    );
  }
}
