import 'package:flutter_test/flutter_test.dart';
import 'package:process_equip_toolbox/utils/temperature_control.dart';

void main() {
  test('50 W 阶跃的开环与 PI 结果与 MATLAB 一致', () {
    final open = simulateTemperature(50, closedLoop: false);
    final pi = simulateTemperature(50, closedLoop: true);
    expect(open.settlingSeconds, isNull);
    expect(open.lateError, closeTo(1.576819775305, 1e-9));
    expect(pi.settlingSeconds, 6038);
    expect(pi.lateError, closeTo(0.002412811477, 1e-9));
    expect(open.saturation, isEmpty);
    expect(pi.saturation, isEmpty);
  });

  test('300 W 过载的饱和区间与 MATLAB 一致', () {
    final open = simulateTemperature(300, closedLoop: false);
    final pi = simulateTemperature(300, closedLoop: true);
    expect(open.lateError, closeTo(9.460918651831, 1e-9));
    expect(pi.settlingSeconds, isNull);
    expect(pi.lateError, closeTo(4.119706796577, 1e-9));
    expect(pi.saturation.first, (start: 1211, end: 1213));
    expect(pi.saturation.last, (start: 4468, end: 14400));
    expect(pi.saturation.fold(0, (n, s) => n + s.end - s.start), 13078);
  });
}
