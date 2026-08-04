import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_colors.dart';
import '../services/download_service.dart';
import '../services/history_service.dart';

/// 计算历史 Tab（PRD §3.5）
/// 列表（时间+类型+摘要）→ 点击详情（复制/删除）→ 清空/导出
class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('计算历史'),
        actions: [
          // 清空全部（带确认）
          IconButton(
            icon: const Icon(Icons.delete_sweep_outlined),
            tooltip: '清空全部',
            onPressed: () => _confirmClear(context),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: HistoryService.instance,
        builder: (context, _) {
          final entries = HistoryService.instance.entries;
          if (entries.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.history, size: 56, color: AppColors.textSub),
                  SizedBox(height: 12),
                  Text('暂无计算记录\n在换算/壁厚/管道页点「保存到历史」即可',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppColors.textSub)),
                ],
              ),
            );
          }
          return Column(
            children: [
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: entries.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, i) => _HistoryTile(entry: entries[i]),
                ),
              ),
              // 底部导出按钮
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () => _exportAll(context),
                      icon: const Icon(Icons.download),
                      label: const Text('导出全部为 txt'),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _confirmClear(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('清空全部记录？'),
        content: const Text('将删除所有计算历史，且不可恢复。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () {
              HistoryService.instance.clear();
              Navigator.pop(ctx);
            },
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('清空'),
          ),
        ],
      ),
    );
  }

  void _exportAll(BuildContext context) {
    final text = HistoryService.instance.buildExportText();
    downloadTextFile(exportFileName(), text);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('已导出 ${exportFileName()}')),
    );
  }
}

/// 历史列表单条
class _HistoryTile extends StatelessWidget {
  const _HistoryTile({required this.entry});

  final HistoryEntry entry;

  /// 类型标签颜色
  Color get _typeColor => switch (entry.type) {
        '换算' => const Color(0xFF1565C0),
        '壁厚' => const Color(0xFF6A1B9A),
        '管道' => const Color(0xFF00838F),
        _ => AppColors.textSub,
      };

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: AppColors.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => _showDetail(context),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              // 类型标签
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: _typeColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  entry.type,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: _typeColor,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              // 摘要 + 时间
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.summary,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textMain,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      entry.timeLabel,
                      style: const TextStyle(
                          fontSize: 12, color: AppColors.textSub),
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

  /// 详情弹窗：完整计算书 + 复制 + 删除
  void _showDetail(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 20,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(entry.type,
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w700)),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.copy, size: 20),
                  tooltip: '复制',
                  onPressed: () async {
                    await Clipboard.setData(
                        ClipboardData(text: entry.detail));
                    if (ctx.mounted) {
                      ScaffoldMessenger.of(ctx).showSnackBar(
                        const SnackBar(content: Text('已复制')),
                      );
                    }
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline, size: 20),
                  tooltip: '删除',
                  onPressed: () {
                    HistoryService.instance.remove(entry.id);
                    Navigator.pop(ctx);
                  },
                ),
              ],
            ),
            Text(entry.timeLabel,
                style:
                    const TextStyle(fontSize: 12, color: AppColors.textSub)),
            const SizedBox(height: 12),
            // 计算书文本（可滚动）
            Flexible(
              child: SingleChildScrollView(
                child: SelectableText(
                  entry.detail,
                  style: const TextStyle(
                      fontSize: 13, height: 1.6, color: AppColors.textMain),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
