/// GB150 壁厚计算数据表（PRD §3.3）
///
/// ⚠️ 数据来源：GB/T 150.2-2024 附录 C
///   - Q245R / Q345R：表 C.1 非合金钢和合金钢钢板许用应力（GB/T 713.2）
///   - S30408：表 C.2 高合金钢板许用应力（GB/T 713.7）
/// 由用户拍摄标准原页录入（2026-08-04），禁止修改数值；如标准更新需重新核对。
///
/// 注意：Q245R/Q345R 的许用应力随【厚度区间】不同而不同（共 6 档），
/// S30408 只有 1 档（1.5~100mm）。温度列到 475℃（Q245R/Q345R）为止，
/// 更高温度在标准表中为空白（不适用）。
library;

/// 许用应力表的材料定义
class PlateMaterial {
  final String name;

  /// 厚度区间列表（按从小到大排序），每个区间含温度→许用应力(MPa)
  final List<ThicknessRange> ranges;

  const PlateMaterial({required this.name, required this.ranges});
}

/// 一个厚度区间的许用应力表
class ThicknessRange {
  /// 区间描述，如 "3~16"、">60~100"
  final String label;

  /// 区间最小厚度（含），mm
  final double minThickness;

  /// 区间最大厚度（含），mm
  final double maxThickness;

  /// 温度(℃) → 许用应力(MPa)
  final Map<int, double> stressByTemp;

  const ThicknessRange({
    required this.label,
    required this.minThickness,
    required this.maxThickness,
    required this.stressByTemp,
  });
}

/// 全部材料许用应力表（录入自 GB/T 150.2-2024 附录 C）
final List<PlateMaterial> plateMaterials = [
  // ================= Q245R（表 C.1，GB/T 713.2）=================
  PlateMaterial(
    name: 'Q245R',
    ranges: [
      ThicknessRange(
        label: '3~16',
        minThickness: 3,
        maxThickness: 16,
        stressByTemp: const {
          20: 148, 100: 147, 150: 140, 200: 131, 250: 117,
          300: 108, 350: 98, 400: 91, 425: 85, 450: 61, 475: 41,
        },
      ),
      ThicknessRange(
        label: '>16~36',
        minThickness: 16,
        maxThickness: 36,
        stressByTemp: const {
          20: 148, 100: 140, 150: 133, 200: 124, 250: 111,
          300: 102, 350: 93, 400: 86, 425: 84, 450: 61, 475: 41,
        },
      ),
      ThicknessRange(
        label: '>36~60',
        minThickness: 36,
        maxThickness: 60,
        stressByTemp: const {
          20: 148, 100: 133, 150: 127, 200: 119, 250: 107,
          300: 98, 350: 89, 400: 82, 425: 80, 450: 61, 475: 41,
        },
      ),
      ThicknessRange(
        label: '>60~100',
        minThickness: 60,
        maxThickness: 100,
        stressByTemp: const {
          20: 137, 100: 123, 150: 117, 200: 109, 250: 98,
          300: 90, 350: 82, 400: 75, 425: 73, 450: 61, 475: 41,
        },
      ),
      ThicknessRange(
        label: '>100~150',
        minThickness: 100,
        maxThickness: 150,
        stressByTemp: const {
          20: 123, 100: 112, 150: 107, 200: 100, 250: 90,
          300: 80, 350: 73, 400: 70, 425: 67, 450: 60, 475: 41,
        },
      ),
      ThicknessRange(
        label: '>150~250',
        minThickness: 150,
        maxThickness: 250,
        stressByTemp: const {
          20: 117, 100: 107, 150: 100, 200: 97, 250: 87,
          300: 77, 350: 70, 400: 67, 425: 64, 450: 60, 475: 41,
        },
      ),
    ],
  ),
  // ================= Q345R（表 C.1，GB/T 713.2）=================
  PlateMaterial(
    name: 'Q345R',
    ranges: [
      ThicknessRange(
        label: '3~16',
        minThickness: 3,
        maxThickness: 16,
        stressByTemp: const {
          20: 189, 100: 189, 150: 189, 200: 183, 250: 167,
          300: 153, 350: 143, 400: 125, 425: 93, 450: 66, 475: 43,
        },
      ),
      ThicknessRange(
        label: '>16~36',
        minThickness: 16,
        maxThickness: 36,
        stressByTemp: const {
          20: 185, 100: 185, 150: 183, 200: 170, 250: 157,
          300: 143, 350: 133, 400: 125, 425: 93, 450: 66, 475: 43,
        },
      ),
      ThicknessRange(
        label: '>36~60',
        minThickness: 36,
        maxThickness: 60,
        stressByTemp: const {
          20: 181, 100: 181, 150: 173, 200: 160, 250: 147,
          300: 133, 350: 123, 400: 117, 425: 93, 450: 66, 475: 43,
        },
      ),
      ThicknessRange(
        label: '>60~100',
        minThickness: 60,
        maxThickness: 100,
        stressByTemp: const {
          20: 181, 100: 181, 150: 167, 200: 150, 250: 137,
          300: 123, 350: 117, 400: 110, 425: 93, 450: 66, 475: 43,
        },
      ),
      ThicknessRange(
        label: '>100~150',
        minThickness: 100,
        maxThickness: 150,
        stressByTemp: const {
          20: 178, 100: 173, 150: 160, 200: 147, 250: 133,
          300: 120, 350: 113, 400: 107, 425: 93, 450: 66, 475: 43,
        },
      ),
      ThicknessRange(
        label: '>150~250',
        minThickness: 150,
        maxThickness: 250,
        stressByTemp: const {
          20: 174, 100: 163, 150: 153, 200: 143, 250: 130,
          300: 117, 350: 110, 400: 103, 425: 93, 450: 66, 475: 43,
        },
      ),
    ],
  ),
  // ================= S30408（表 C.2，GB/T 713.7，仅 1 档）=================
  PlateMaterial(
    name: 'S30408',
    ranges: [
      ThicknessRange(
        label: '1.5~100',
        minThickness: 1.5,
        maxThickness: 100,
        // 表中 475℃ 一档为空白（跳过），温度直接 400 -> 450
        stressByTemp: const {
          20: 153, 100: 153, 150: 140, 200: 130, 250: 122,
          300: 114, 350: 111, 400: 107, 450: 103,
        },
      ),
    ],
  ),
];

/// GB/T 709 钢板标准厚度序列（PRD §3.3，mm）
const List<double> standardPlateThickness = [
  6, 8, 10, 12, 14, 16, 18, 20, 22, 25, 28, 30, 32, 36, 40, 45, 50, 55, 60,
];

/// 向上圆整：取 ≥ [designThickness] 的最小标准钢板厚度（mm）
/// 若超过序列上限则返回 null（表示标准钢板不适用，需定制）
double? roundUpToStandardPlate(double designThickness) {
  for (final t in standardPlateThickness) {
    if (t >= designThickness - 1e-9) return t;
  }
  return null;
}
