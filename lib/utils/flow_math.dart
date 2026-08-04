import 'dart:math' as math;

import '../data/fitting_data.dart';

/// 管道压降计算（PRD §3.4）
///
/// 计算链：
///  1. v = 4Q/πd² （若输入流量 Q，m³/h）
///  2. Re = ρ·v·d/μ
///  3. 流态：Re<2300 层流 λ=64/Re；2300≤Re≤4000 过渡（提示 λ≈0.03）；
///     Re>4000 湍流 → Haaland 显式公式 1/√λ = −1.8·lg[(ε/D/3.7)^1.11 + 6.9/Re]
///  4. Δp = (λ·L/d + Σζ)·(ρ·v²/2)（Pa）
///
/// 单位约定：d、ε 用 mm（同单位比，相对粗糙度 ε/d 无量纲），L 用 m，Q 用 m³/h。

/// 流态分类
enum FlowRegime { laminar, transition, turbulent }

/// 管道压降计算结果
class PipeFlowResult {
  final double velocity; // 流速 v（m/s）
  final double reynolds; // Re
  final FlowRegime regime; // 流态
  final double lambda; // 摩擦系数 λ
  final double sumZeta; // 局部阻力系数合计 Σζ
  final double pressureDropPa; // 总压降 Δp（Pa）

  const PipeFlowResult({
    required this.velocity,
    required this.reynolds,
    required this.regime,
    required this.lambda,
    required this.sumZeta,
    required this.pressureDropPa,
  });

  /// 流态中文名
  String get regimeName => switch (regime) {
        FlowRegime.laminar => '层流',
        FlowRegime.transition => '过渡流',
        FlowRegime.turbulent => '湍流',
      };

  double get pressureDropKPa => pressureDropPa / 1000;
}

/// 由流量 Q（m³/h）换算流速 v（m/s）：v = 4Q/πd²
double calcVelocityFromFlow({required double flowM3h, required double dMm}) {
  final d = dMm / 1000; // mm -> m
  final q = flowM3h / 3600; // m³/h -> m³/s
  return 4 * q / (math.pi * d * d);
}

/// 雷诺数 Re = ρ·v·d/μ（d 换算为 m）
double calcReynolds({
  required double rho,
  required double velocity,
  required double dMm,
  required double mu,
}) {
  return rho * velocity * (dMm / 1000) / mu;
}

/// 流态判断
FlowRegime classifyRegime(double re) {
  if (re < 2300) return FlowRegime.laminar;
  if (re <= 4000) return FlowRegime.transition;
  return FlowRegime.turbulent;
}

/// 摩擦系数 λ
///  - 层流：λ = 64/Re
///  - 过渡：λ ≈ 0.03（近似提示）
///  - 湍流：Haaland 显式公式
double calcLambda({
  required FlowRegime regime,
  required double reynolds,
  required double epsilonMm,
  required double dMm,
}) {
  switch (regime) {
    case FlowRegime.laminar:
      return 64 / reynolds;
    case FlowRegime.transition:
      return 0.03; // 过渡区近似值
    case FlowRegime.turbulent:
      // 1/√λ = −1.8·lg[(ε/D/3.7)^1.11 + 6.9/Re]
      final relRoughness = epsilonMm / dMm; // 相对粗糙度（无量纲）
      final a = math.pow(relRoughness / 3.7, 1.11) + 6.9 / reynolds;
      final invSqrtLambda = -1.8 * _log10(a);
      return 1 / (invSqrtLambda * invSqrtLambda);
  }
}

/// 局部阻力系数合计 Σζ（管件数量 × 各自 ζ）
double sumZetaOf({required Map<String, int> fittingCounts}) {
  var sum = 0.0;
  for (final f in fittingZetaTable) {
    sum += f.zeta * (fittingCounts[f.name] ?? 0);
  }
  return sum;
}

/// 总压降 Δp = (λ·L/d + Σζ)·(ρ·v²/2)（Pa）
double calcPressureDrop({
  required double lambda,
  required double lM,
  required double dMm,
  required double sumZeta,
  required double rho,
  required double velocity,
}) {
  final d = dMm / 1000; // mm -> m
  return (lambda * lM / d + sumZeta) * rho * velocity * velocity / 2;
}

/// 综合计算入口（全部输入校验由调用方完成）
///  - [velocity] 与 [flowM3h] 二选一：传 velocity 用流速；只传 flowM3h 则换算
///  - [sumZetaOverride]：手动指定总局部阻力系数（高级选项「手输 Σζ」），
///    非 null 时忽略 [fittingCounts]
PipeFlowResult calcPipeFlow({
  required double dMm,
  required double lM,
  double? velocity,
  double? flowM3h,
  required double rho,
  required double mu,
  required double epsilonMm,
  Map<String, int> fittingCounts = const {},
  double? sumZetaOverride,
}) {
  // 1. 流速（优先直接用 v，否则由 Q 换算）
  final v = velocity ?? calcVelocityFromFlow(flowM3h: flowM3h!, dMm: dMm);

  // 2. 雷诺数
  final re = calcReynolds(rho: rho, velocity: v, dMm: dMm, mu: mu);

  // 3. 流态 + λ
  final regime = classifyRegime(re);
  final lambda = calcLambda(
      regime: regime, reynolds: re, epsilonMm: epsilonMm, dMm: dMm);

  // 4. 局部阻力 + 总压降
  final sumZeta = sumZetaOverride ?? sumZetaOf(fittingCounts: fittingCounts);
  final dp = calcPressureDrop(
      lambda: lambda, lM: lM, dMm: dMm, sumZeta: sumZeta, rho: rho, velocity: v);

  return PipeFlowResult(
    velocity: v,
    reynolds: re,
    regime: regime,
    lambda: lambda,
    sumZeta: sumZeta,
    pressureDropPa: dp,
  );
}

/// 以 10 为底的对数
double _log10(double x) => math.log(x) / math.ln10;
