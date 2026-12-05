import 'package:flutter/material.dart';

import '../app_colors.dart';
import '../main.dart';
import '../services/history_service.dart';
import 'temperature_control_page.dart';

/// 欢迎首页（PRD §3.1）
/// 顶部标题 + 4 个大图标卡片入口 + 最近计算记录（占位）
class HomePage extends StatelessWidget {
  const HomePage({super.key, required this.onNavigate});

  /// 点击卡片时切换底部 Tab（由 MainShell 传入）
  final ValueChanged<int> onNavigate;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const SizedBox(height: 24),
            // ---- 顶部：标题 + 副标题 ----
            const Text(
              '过控工程工具箱',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: AppColors.textMain,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              '过程装备专业计算助手',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: AppColors.textSub),
            ),
            const SizedBox(height: 32),

            // ---- 中部：4 个大图标卡片入口 ----
            _EntryCard(
              icon: Icons.swap_horiz,
              title: '单位换算',
              subtitle: '压力 · 温度 · 粘度 · 功率 · 流量',
              onTap: () => onNavigate(MainShell.convertIndex),
            ),
            const SizedBox(height: 12),
            _EntryCard(
              icon: Icons.straighten,
              title: '壁厚计算',
              subtitle: 'GB150 内压圆筒 · 许用应力联动',
              onTap: () => onNavigate(MainShell.thicknessIndex),
            ),
            const SizedBox(height: 12),
            _EntryCard(
              icon: Icons.water_drop,
              title: '管道压降',
              subtitle: 'Re 流态判断 · Haaland · 局部阻力',
              onTap: () => onNavigate(MainShell.pipeIndex),
            ),
            const SizedBox(height: 12),
            _EntryCard(
              icon: Icons.history,
              title: '计算历史',
              subtitle: '记录 · 导出 txt',
              onTap: () => onNavigate(MainShell.historyIndex),
            ),
            const SizedBox(height: 12),
            _EntryCard(
              icon: Icons.thermostat,
              title: '温度闭环仿真',
              subtitle: '制冷实验台 · 热负荷阶跃 · 开环与 PI',
              onTap: () => Navigator.of(context).push<void>(MaterialPageRoute(
                builder: (_) => const TemperatureControlPage(),
              )),
            ),
            const SizedBox(height: 32),

            // ---- 底部：最近计算记录（最近 5 条，PRD §3.1）----
            const Text(
              '最近计算',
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
                    child: const Padding(
                      padding: EdgeInsets.all(20),
                      child: Text(
                        '暂无计算记录，完成一次计算后会自动出现在这里～',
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
                                horizontal: 16, vertical: 10),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color:
                                        AppColors.resultBg,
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
                                        color: AppColors.textMain),
                                  ),
                                ),
                                Text(
                                  e.timeLabel,
                                  style: const TextStyle(
                                      fontSize: 11,
                                      color: AppColors.textSub),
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
        ),
      ),
    );
  }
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
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.blue.shade50),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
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
