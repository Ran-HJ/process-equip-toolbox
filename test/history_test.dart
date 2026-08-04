import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:process_equip_toolbox/services/history_service.dart';

HistoryEntry makeEntry(String id, String type, {String summary = '测试摘要'}) {
  return HistoryEntry(
    id: id,
    type: type,
    summary: summary,
    detail: '【过控工程工具箱】$type 测试详情',
    time: DateTime(2026, 8, 4, 14, 30),
  );
}

void main() {
  setUp(() {
    // 重置单例状态 + mock 存储
    SharedPreferences.setMockInitialValues({});
    final s = HistoryService.instance;
    // 单例是常驻的，直接清内存（不走 persist）
    s.clear();
  });

  test('增删查：add 放最前，remove 按 id 删', () async {
    final s = HistoryService.instance;
    await s.add(makeEntry('1', '换算'));
    await s.add(makeEntry('2', '壁厚'));
    expect(s.entries.length, 2);
    expect(s.entries.first.id, '2'); // 新的在前

    await s.remove('1');
    expect(s.entries.length, 1);
    expect(s.entries.first.id, '2');
  });

  test('recent(n) 只取最近 n 条', () async {
    final s = HistoryService.instance;
    for (var i = 1; i <= 5; i++) {
      await s.add(makeEntry('$i', '换算'));
    }
    expect(s.recent(3).length, 3);
    expect(s.recent(3).first.id, '5');
    expect(s.recent(99).length, 5);
  });

  test('clear 清空全部', () async {
    final s = HistoryService.instance;
    await s.add(makeEntry('1', '换算'));
    await s.clear();
    expect(s.entries, isEmpty);
  });

  test('持久化：写入后重新 load 能读回（模拟刷新页面）', () async {
    final s = HistoryService.instance;
    await s.add(makeEntry('1', '壁厚', summary: 'δ=6.87mm'));
    await s.add(makeEntry('2', '管道', summary: 'Re=74627'));

    // 模拟 App 重启：新读存储
    final s2 = HistoryService.instance;
    await s2.load();
    expect(s2.entries.length, 2);
    expect(s2.entries.first.summary, 'Re=74627'); // 新的在前
    expect(s2.entries.last.type, '壁厚');
    expect(s2.entries.last.detail, '【过控工程工具箱】壁厚 测试详情');
  });

  test('buildExportText 包含全部记录与表头', () async {
    final s = HistoryService.instance;
    await s.add(makeEntry('1', '换算'));
    await s.add(makeEntry('2', '管道'));
    final text = s.buildExportText();
    expect(text, contains('【过控工程工具箱】计算记录'));
    expect(text, contains('共 2 条'));
    expect(text, contains('第 1 条'));
    expect(text, contains('第 2 条'));
    expect(text, contains('测试详情'));
  });

  test('空历史导出提示', () async {
    final text = HistoryService.instance.buildExportText();
    expect(text, contains('暂无计算记录'));
  });
}
