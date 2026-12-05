import 'dart:ui' show Size;

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:process_equip_toolbox/main.dart';
import 'package:process_equip_toolbox/services/history_service.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await HistoryService.instance.clear();
  });

  testWidgets('应用可以启动并显示首页', (WidgetTester tester) async {
    // 启动时 MainShell 会 load 历史，需要 mock 存储
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const ProEquipToolboxApp());

    // 首页标题可见
    expect(find.text('过控工程工具箱'), findsOneWidget);
    // 底部导航 5 个入口都在
    expect(find.text('换算'), findsOneWidget);
    expect(find.text('壁厚'), findsOneWidget);
    expect(find.text('管道'), findsOneWidget);
    expect(find.text('历史'), findsOneWidget);
  });

  testWidgets('首页语言可以往返切换，冷却水入口直达', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1200, 950));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const ProEquipToolboxApp());
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    expect(find.text('Process Equip Toolbox'), findsOneWidget);
    expect(find.text('Pipes'), findsOneWidget);
    await tester.tap(find.text('简体中文'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('冷却水热平衡'));
    await tester.pumpAndSettle();
    expect(find.text('载入冷凝冷却水算例'), findsOneWidget);
  });
}
