import '../data/gb150_data.dart';

/// GB150.3 内压圆筒壁厚计算（PRD §3.3）
///
/// 公式：δ = p·Di / (2[σ]ᵗ·φ − p)
///  - p  ：设计压力（MPa）
///  - Di ：内径（mm）
///  - [σ]ᵗ：设计温度下材料许用应力（MPa）
///  - φ  ：焊接接头系数
///
/// 返回计算厚度 δ（mm）。
/// 注意：分母必须为正（2[σ]ᵗ·φ > p），否则物理上不成立，调用前先检查 [isValidDenominator]。
double calcCalcThickness({
  required double p,
  required double di,
  required double sigma,
  required double phi,
}) {
  return p * di / (2 * sigma * phi - p);
}

/// 分母是否有效：2[σ]ᵗ·φ − p > 0
bool isValidDenominator({
  required double p,
  required double sigma,
  required double phi,
}) {
  return 2 * sigma * phi - p > 0;
}

/// 设计厚度 δₙ,c = δ + C₂（mm）
double calcDesignThickness({required double delta, required double c2}) {
  return delta + c2;
}

/// 校核：名义厚度 δₙ 是否满足设计要求（用原始 double 比较，PRD §5）
bool isSatisfied({required double deltaN, required double designThickness}) {
  return deltaN >= designThickness - 1e-9;
}

/// 综合计算入口：返回壁厚计算结果
/// 返回 null 表示输入无效或分母不成立（调用方用 [isValidDenominator] 先判断）
class ThicknessResult {
  final double calcThickness; // 计算厚度 δ
  final double designThickness; // 设计厚度 δ + C₂
  final double? recommendedNominal; // 推荐名义厚度（圆整后），null 表示超序列
  final bool? satisfied; // 校核结论（填了 δₙ 才有）
  final String conclusion; // 校核结论文本

  const ThicknessResult({
    required this.calcThickness,
    required this.designThickness,
    required this.recommendedNominal,
    required this.satisfied,
    required this.conclusion,
  });
}

/// 完整壁厚计算（含圆整与校核）
ThicknessResult? calcThicknessResult({
  required double p,
  required double di,
  required double sigma,
  required double phi,
  required double c2,
  double? deltaN, // 名义厚度，可空（空则只给推荐）
}) {
  if (p <= 0 || di <= 0 || sigma <= 0 || phi <= 0 || phi > 1 || c2 < 0) {
    return null;
  }
  if (!isValidDenominator(p: p, sigma: sigma, phi: phi)) return null;

  final delta = calcCalcThickness(p: p, di: di, sigma: sigma, phi: phi);
  final design = calcDesignThickness(delta: delta, c2: c2);
  final recommended = roundUpToStandardPlate(design);

  bool? satisfied;
  String conclusion;
  if (deltaN == null) {
    conclusion = '未输入名义厚度，仅给出推荐值';
  } else {
    satisfied = isSatisfied(deltaN: deltaN, designThickness: design);
    conclusion = satisfied
        ? '✔ 满足要求'
        : '✘ 不满足${recommended != null ? '（建议取推荐厚度 ${recommended.toStringAsFixed(0)} mm）' : '（超出标准钢板范围，需定制）'}';
  }

  return ThicknessResult(
    calcThickness: delta,
    designThickness: design,
    recommendedNominal: recommended,
    satisfied: satisfied,
    conclusion: conclusion,
  );
}
