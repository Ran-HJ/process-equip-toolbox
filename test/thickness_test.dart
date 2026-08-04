import 'package:flutter_test/flutter_test.dart';

import 'package:process_equip_toolbox/data/gb150_data.dart';
import 'package:process_equip_toolbox/utils/thickness_math.dart';

void main() {
  group('壁厚计算（PRD §3.3 验收用例）', () {
    test('验收：p=1.6, Di=1000, [σ]t=137.9, φ=0.85, C2=2, δn=12 → 满足', () {
      final r = calcThicknessResult(
        p: 1.6, di: 1000, sigma: 137.9, phi: 0.85, c2: 2, deltaN: 12,
      )!;
      expect(r.calcThickness, closeTo(6.87, 0.01));
      expect(r.designThickness, closeTo(8.87, 0.01));
      expect(r.recommendedNominal, 10);
      expect(r.satisfied, true);
      expect(r.conclusion, contains('满足'));
    });

    test('验收：同上但 δn=8 → 不满足（建议 10mm）', () {
      final r = calcThicknessResult(
        p: 1.6, di: 1000, sigma: 137.9, phi: 0.85, c2: 2, deltaN: 8,
      )!;
      expect(r.designThickness, closeTo(8.87, 0.01));
      expect(r.satisfied, false);
      expect(r.conclusion, contains('不满足'));
      expect(r.conclusion, contains('10'));
    });

    test('δn 留空 → 只给推荐，无校核结论', () {
      final r = calcThicknessResult(
        p: 1.6, di: 1000, sigma: 137.9, phi: 0.85, c2: 2,
      )!;
      expect(r.satisfied, isNull);
      expect(r.recommendedNominal, 10);
    });

    test('分母不成立（2[σ]t·φ ≤ p）返回 null', () {
      final r = calcThicknessResult(
        p: 200, di: 1000, sigma: 100, phi: 0.85, c2: 2, deltaN: 12,
      );
      expect(r, isNull);
    });

    test('非法输入返回 null', () {
      expect(calcThicknessResult(p: 0, di: 1000, sigma: 100, phi: 0.85, c2: 2), isNull);
      expect(calcThicknessResult(p: 1, di: -5, sigma: 100, phi: 0.85, c2: 2), isNull);
      expect(calcThicknessResult(p: 1, di: 1000, sigma: 100, phi: 1.5, c2: 2), isNull);
      expect(calcThicknessResult(p: 1, di: 1000, sigma: 100, phi: 0.85, c2: -1), isNull);
    });
  });

  group('许用应力表（GB/T 150.2-2024 附录C 录入核对）', () {
    test('三种材料都在表里', () {
      expect(plateMaterials.map((m) => m.name), containsAll(['Q245R', 'Q345R', 'S30408']));
    });

    test('Q245R 有 6 个厚度档，Q345R 有 6 个，S30408 有 1 个', () {
      final q245r = plateMaterials.firstWhere((m) => m.name == 'Q245R');
      final q345r = plateMaterials.firstWhere((m) => m.name == 'Q345R');
      final s30408 = plateMaterials.firstWhere((m) => m.name == 'S30408');
      expect(q245r.ranges.length, 6);
      expect(q345r.ranges.length, 6);
      expect(s30408.ranges.length, 1);
    });

    test('抽查：Q245R 3~16mm @20℃ = 148；Q345R 3~16mm @20℃ = 189', () {
      final q245r = plateMaterials.firstWhere((m) => m.name == 'Q245R');
      final q345r = plateMaterials.firstWhere((m) => m.name == 'Q345R');
      expect(q245r.ranges[0].stressByTemp[20], 148);
      expect(q345r.ranges[0].stressByTemp[20], 189);
    });

    test('抽查：S30408 @100℃ = 153，@450℃ = 103，无 425℃ 档', () {
      final s30408 = plateMaterials.firstWhere((m) => m.name == 'S30408');
      expect(s30408.ranges[0].stressByTemp[100], 153);
      expect(s30408.ranges[0].stressByTemp[450], 103);
      expect(s30408.ranges[0].stressByTemp.containsKey(425), isFalse);
    });

    test('抽查：Q245R 同温度不同厚度档数值不同（20℃: 148 vs 137）', () {
      final q245r = plateMaterials.firstWhere((m) => m.name == 'Q245R');
      expect(q245r.ranges[0].stressByTemp[20], 148);
      expect(q245r.ranges[3].stressByTemp[20], 137);
    });
  });

  group('钢板标准厚度圆整（GB/T 709）', () {
    test('向上圆整到标准厚度', () {
      expect(roundUpToStandardPlate(6.0), 6);
      expect(roundUpToStandardPlate(8.87), 10);
      expect(roundUpToStandardPlate(9.0), 10);
      expect(roundUpToStandardPlate(24.5), 25);
      expect(roundUpToStandardPlate(55.1), 60);
    });

    test('超过序列上限返回 null', () {
      expect(roundUpToStandardPlate(60.01), isNull);
      expect(roundUpToStandardPlate(100), isNull);
    });
  });
}
