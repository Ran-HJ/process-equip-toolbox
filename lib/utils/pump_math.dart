import 'flow_math.dart';

typedef HeadPoint = ({double flow, double head});

/// 流量用 L/min，扬程用 m，附加设备压降用 kPa。
class PipeNetwork {
  const PipeNetwork(
    this.diameter,
    this.length,
    this.density,
    this.viscosity,
    this.roughness,
    this.zeta,
  );

  final double diameter, length, density, viscosity, roughness, zeta;

  double flowAtRe(double re) =>
      re *
      viscosity /
      (density * diameter / 1000) *
      (1000 / 60) /
      calcVelocityFromFlow(flowM3h: 1, dMm: diameter);

  double head(
    double flow,
    double staticHead,
    double deviceKpa,
    double referenceFlow,
  ) {
    final pipePa = flow == 0
        ? 0.0
        : calcPipeFlow(
            dMm: diameter,
            lM: length,
            flowM3h: flow * 0.06,
            rho: density,
            mu: viscosity,
            epsilonMm: roughness,
            sumZetaOverride: zeta,
          ).pressureDropPa;
    final ratio = flow / referenceFlow;
    return staticHead +
        (pipePa + deviceKpa * 1000 * ratio * ratio) / (density * 9.80665);
  }
}

/// 按泵数据折线分段求交。流态切换处两侧分别求根，排除跨跳变的伪交点。
List<HeadPoint> findWorkingPoints(
  List<HeadPoint> pump,
  double Function(double) networkHead,
  List<double> regimeBoundaries,
) {
  final roots = <HeadPoint>[];
  void add(double q, double h) {
    if (roots.isEmpty || (q - roots.last.flow).abs() > 1e-8) {
      roots.add((flow: q, head: h));
    }
  }

  for (var i = 1; i < pump.length; i++) {
    final a = pump[i - 1], b = pump[i];
    double pumpHead(double q) =>
        a.head + (b.head - a.head) * (q - a.flow) / (b.flow - a.flow);
    double residual(double q) => pumpHead(q) - networkHead(q);
    final cuts = [
      a.flow,
      ...regimeBoundaries.where((q) => q > a.flow && q < b.flow),
      b.flow,
    ]..sort();
    for (var j = 1; j < cuts.length; j++) {
      final left = cuts[j - 1], right = cuts[j];
      final gap = (right - left) * 1e-9;
      var lo = regimeBoundaries.contains(left) ? left + gap : left;
      var hi = regimeBoundaries.contains(right) ? right - gap : right;
      if (residual(left).abs() < 1e-8) add(left, pumpHead(left));
      final f = residual(lo), g = residual(hi);
      if (!f.isFinite || !g.isFinite || f * g >= 0) continue;
      for (var n = 0; n < 64; n++) {
        final mid = (lo + hi) / 2;
        if ((residual(mid) > 0) == (f > 0)) {
          lo = mid;
        } else {
          hi = mid;
        }
      }
      final q = (lo + hi) / 2;
      if (residual(q).abs() < 1e-8) add(q, pumpHead(q));
    }
    if (residual(b.flow).abs() < 1e-8) add(b.flow, b.head);
  }
  return roots;
}
