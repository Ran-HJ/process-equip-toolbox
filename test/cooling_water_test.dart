import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:process_equip_toolbox/pages/pipe_page.dart';
import 'package:process_equip_toolbox/utils/cooling_water_math.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('冷凝水侧算例与零温升校验', () {
    final result = calcCoolingWater(
      dutyW: 400,
      inletC: 25,
      outletC: 28,
      density: 997,
      specificHeat: 4180,
      measuredLMin: 1.92,
    )!;
    expect(result.flowM3h, closeTo(0.115178, 0.000001));
    expect(result.waterDutyW, closeTo(400.07616, 1e-8));
    expect(result.deviationPercent, closeTo(0.01904, 1e-8));
    expect(
      calcCoolingWater(
        dutyW: 400,
        inletC: 25,
        outletC: 25,
        density: 997,
        specificHeat: 4180,
      ),
      isNull,
    );
  });

  testWidgets('算例流量和密度带回管道页', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const MaterialApp(home: PipePage()));
    await tester.tap(find.text('冷却水流量与热平衡'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('载入冷凝冷却水算例'));
    await tester.pumpAndSettle();
    final transfer = find.text('将所需流量带入管道页');
    await tester.ensureVisible(transfer);
    await tester.tap(transfer);
    await tester.pumpAndSettle();
    final fields = tester.widgetList<TextField>(find.byType(TextField));
    final flow = fields.singleWhere(
      (f) => f.decoration?.labelText == '流量 Q（m³/h）',
    );
    final rho = fields.singleWhere(
      (f) => f.decoration?.labelText == '密度 ρ（kg/m³）',
    );
    expect(double.parse(flow.controller!.text), closeTo(0.115178, 0.000001));
    expect(double.parse(rho.controller!.text), 997);
  });
}
