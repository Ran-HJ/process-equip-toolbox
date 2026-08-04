/// 常见管件局部阻力系数表（PRD §3.4 高级选项）
///
/// ⚠️ 数据来源：《化工原理》/《过程流体机械》教材附录局部阻力系数表
/// （用户 2026-08-04 提供，与 PRD 一致），禁止编造数值。
library;

/// 一种管件的局部阻力系数
class Fitting {
  final String name;
  final double zeta;

  const Fitting(this.name, this.zeta);
}

/// 常见管件 ζ 表（数量输入 → Σζ 自动累加）
const List<Fitting> fittingZetaTable = [
  Fitting('90°弯头', 0.75),
  Fitting('45°弯头', 0.35),
  Fitting('闸阀（全开）', 0.17),
  Fitting('截止阀（全开）', 6.0),
  Fitting('球阀', 0.05),
  Fitting('三通', 1.0),
];
