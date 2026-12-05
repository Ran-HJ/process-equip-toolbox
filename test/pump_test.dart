import 'package:flutter_test/flutter_test.dart';
import 'package:process_equip_toolbox/utils/pump_math.dart';

void main() {
  const network = PipeNetwork(20, 10, 997, 0.001005, 0.05, 0);
  test('冷却水管网与演示泵在 2 L/min 相交', () {
    double head(double q) => network.head(q, 0, 60, 2);
    final roots = findWorkingPoints(
      [(flow: 0, head: 8.1454324734), (flow: 4, head: 4.1454324734)],
      head,
      [network.flowAtRe(2300), network.flowAtRe(4000)],
    );
    expect(roots.single.flow, closeTo(2, 1e-8));
    expect(roots.single.head, closeTo(6.1454324734, 1e-8));
    expect(network.flowAtRe(2300), closeTo(2.1851, 0.0002));
  });

  test('流态跳变处不产生交点', () {
    final roots = findWorkingPoints(
      [(flow: 0, head: 2), (flow: 4, head: 2)],
      (q) => q < 2 ? 1 : 3,
      [2],
    );
    expect(roots, isEmpty);
  });
}
