import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:process_equip_toolbox/main.dart';

void main() {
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
}
