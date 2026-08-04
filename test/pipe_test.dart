import 'package:flutter_test/flutter_test.dart';

import 'package:process_equip_toolbox/utils/flow_math.dart';

void main() {
  group('管道压降（PRD §3.4 验收用例）', () {
    test('验收：光滑管 d=50, L=100, v=1.5, ρ=1000, μ=1.005e-3, ε=0 → Re≈74600 湍流', () {
      final r = calcPipeFlow(
        dMm: 50,
        lM: 100,
        velocity: 1.5,
        rho: 1000,
        mu: 1.005e-3,
        epsilonMm: 0,
      );
      expect(r.velocity, closeTo(1.5, 1e-9));
      expect(r.reynolds, closeTo(74600, 500)); // ≈74627
      expect(r.regime, FlowRegime.turbulent);
      expect(r.regimeName, '湍流');
      expect(r.lambda, closeTo(0.019, 0.002)); // ≈0.0189
      expect(r.pressureDropPa, closeTo(43000, 2000)); // ≈42600 Pa ≈ 43 kPa
      expect(r.pressureDropKPa, closeTo(43, 2));
    });

    test('验收：同光滑管但 ε=0.05 + 90°弯头×4 → λ 略升，Δp 增 ≈3.4kPa', () {
      // 光滑管基准（无局部阻力）
      final smooth = calcPipeFlow(
        dMm: 50,
        lM: 100,
        velocity: 1.5,
        rho: 1000,
        mu: 1.005e-3,
        epsilonMm: 0,
      );
      // 粗糙 + 弯头×4
      final rough = calcPipeFlow(
        dMm: 50,
        lM: 100,
        velocity: 1.5,
        rho: 1000,
        mu: 1.005e-3,
        epsilonMm: 0.05,
        fittingCounts: {'90°弯头': 4},
      );
      expect(rough.sumZeta, closeTo(3.0, 1e-9)); // 4×0.75
      expect(rough.lambda, greaterThan(smooth.lambda)); // λ 略升
      // 局部阻力贡献：Σζ·(ρv²/2) = 3×1125 = 3375 Pa ≈ 3.4 kPa
      final zetaContribution = rough.sumZeta * (1000 * 1.5 * 1.5 / 2);
      expect(zetaContribution, closeTo(3375, 1e-6));
      // 粗糙+局部 比 光滑 的增量 ≈ 粗糙导致的 λ 增量 + 3.4kPa
      final dpIncrease = rough.pressureDropPa - smooth.pressureDropPa;
      expect(dpIncrease, greaterThan(3300));
    });

    test('层流：Re<2300 → λ=64/Re', () {
      final r = calcPipeFlow(
        dMm: 50,
        lM: 100,
        velocity: 0.02,
        rho: 1000,
        mu: 1.005e-3,
        epsilonMm: 0,
      );
      expect(r.reynolds, lessThan(2300));
      expect(r.regime, FlowRegime.laminar);
      expect(r.lambda, closeTo(64 / r.reynolds, 1e-12));
    });

    test('过渡流：2300≤Re≤4000 → 提示 λ≈0.03', () {
      final r = calcPipeFlow(
        dMm: 50,
        lM: 100,
        velocity: 0.07,
        rho: 1000,
        mu: 1.005e-3,
        epsilonMm: 0.05,
      );
      expect(r.reynolds, inInclusiveRange(2300, 4000));
      expect(r.regime, FlowRegime.transition);
      expect(r.lambda, closeTo(0.03, 1e-12));
    });

    test('流量输入：Q=10.6 m³/h → v = 4Q/πd²', () {
      final r = calcPipeFlow(
        dMm: 50,
        lM: 100,
        flowM3h: 10.6,
        rho: 1000,
        mu: 1.005e-3,
        epsilonMm: 0.05,
      );
      // v = 4*(10.6/3600)/(π*0.05²) ≈ 1.5 m/s
      expect(r.velocity, closeTo(1.5, 0.01));
    });

    test('手输 Σζ 覆盖管件数量', () {
      final manual = calcPipeFlow(
        dMm: 50,
        lM: 100,
        velocity: 1.5,
        rho: 1000,
        mu: 1.005e-3,
        epsilonMm: 0,
        fittingCounts: {'90°弯头': 4},
        sumZetaOverride: 5.0,
      );
      expect(manual.sumZeta, closeTo(5.0, 1e-9));
      // 5.0 × (ρv²/2) = 5×1125 = 5625
      expect(
        manual.pressureDropPa,
        closeTo(
          (manual.lambda * 100 / 0.05 + 5.0) * (1000 * 1.5 * 1.5 / 2),
          1e-6,
        ),
      );
    });

    test('粗糙度对 λ 的影响：ε 越大 λ 越大（湍流）', () {
      final smooth = calcPipeFlow(
        dMm: 50, lM: 100, velocity: 1.5, rho: 1000, mu: 1.005e-3, epsilonMm: 0,
      );
      final rough = calcPipeFlow(
        dMm: 50, lM: 100, velocity: 1.5, rho: 1000, mu: 1.005e-3, epsilonMm: 0.5,
      );
      expect(rough.lambda, greaterThan(smooth.lambda));
    });
  });
}
