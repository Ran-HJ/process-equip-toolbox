import 'package:flutter_test/flutter_test.dart';
import 'package:process_equip_toolbox/utils/cooling_loop_case.dart';

void main() {
  test('基准、增负荷与临界点可独立复算', () {
    expect(CoolingLoopCase.workingPoint.flow, closeTo(2, 1e-8));
    expect(CoolingLoopCase.limitWatts, closeTo(416.746, 1e-6));
    expect(CoolingLoopCase.requiredFlow(400), closeTo(1.9196345, 1e-7));
    expect(CoolingLoopCase.requiredFlow(450), closeTo(2.1595888, 1e-7));
    expect(CoolingLoopCase.meetsDemand(400), isTrue);
    expect(CoolingLoopCase.meetsDemand(450), isFalse);
    expect(CoolingLoopCase.meetsDemand(416.746), isTrue);
    expect(CoolingLoopCase.meetsDemand(CoolingLoopCase.limitWatts), isTrue);
    expect(
      CoolingLoopCase.meetsDemand(CoolingLoopCase.limitWatts + 0.00001),
      isFalse,
    );
    final report = CoolingLoopCase.report(450);
    expect(report, contains('450 W'));
    expect(report, contains('416.746'));
    expect(report, contains('Haaland'));
    expect(report, contains('不足'));
  });
}
