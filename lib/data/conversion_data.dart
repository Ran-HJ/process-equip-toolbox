/// 单位换算数据表（PRD §3.2）
///
/// 设计：每个单位组以「基准单位」为锚（如压力组基准 = kPa），
/// 组内每个单位定义两方向换算函数：
///   toBase(v)   ：本单位的数值 v -> 基准单位数值
///   fromBase(v) ：基准单位数值 v -> 本单位数值
/// 线性单位（乘因子即可）用 Unit.linear，温度等非线性换算用 Unit.custom。
library;

/// 单个单位
class Unit {
  final String name;

  /// 线性换算：1 基准单位 = [factor] × 本单位（如 1 kPa = 1 × kPa）
  final double? factor;

  /// 自定义换算（温度等非线性），两者同时为 null 时用 factor
  final double Function(double)? toBaseFn;
  final double Function(double)? fromBaseFn;

  const Unit.linear(this.name, this.factor)
      : toBaseFn = null,
        fromBaseFn = null;

  const Unit.custom(this.name, this.toBaseFn, this.fromBaseFn)
      : factor = null;

  /// 本单位数值 -> 基准单位数值
  double toBase(double v) {
    final f = factor;
    if (f != null) return v * f;
    return toBaseFn!(v);
  }

  /// 基准单位数值 -> 本单位数值
  double fromBase(double v) {
    final f = factor;
    if (f != null) return v / f;
    return fromBaseFn!(v);
  }
}

/// 一个单位组（类别）
class UnitGroup {
  final String name;
  final List<Unit> units;

  const UnitGroup(this.name, this.units);
}

/// 5 个单位组（PRD §3.2）
/// 换算因子来源：国际单位制定义（SI）+ 常用工程换算
final List<UnitGroup> conversionGroups = [
  // ---- 压力（基准 kPa）----
  UnitGroup('压力', [
    Unit.linear('kPa', 1),
    Unit.linear('MPa', 1000),
    Unit.linear('bar', 100),
    Unit.linear('atm', 101.325),
    Unit.linear('psi', 6.894757),
    Unit.linear('mmHg', 0.133322387),
    Unit.linear('mmH2O', 0.00980665),
  ]),
  // ---- 温度（基准 K，非比例换算，单独处理）----
  UnitGroup('温度', [
    // ℃ -> K：+273.15；K -> ℃：-273.15
    Unit.custom('℃', (c) => c + 273.15, (k) => k - 273.15),
    // ℉ -> K：(℉+459.67)×5/9；K -> ℉：K×9/5-459.67
    Unit.custom('℉', (f) => (f + 459.67) * 5 / 9, (k) => k * 9 / 5 - 459.67),
    Unit.linear('K', 1),
  ]),
  // ---- 动力粘度（基准 Pa·s）----
  UnitGroup('粘度', [
    Unit.linear('Pa·s', 1),
    Unit.linear('mPa·s', 0.001),
    Unit.linear('cP', 0.001), // 1 cP = 1 mPa·s
    Unit.linear('P', 0.1), // 1 P = 0.1 Pa·s
    Unit.linear('kg/(m·s)', 1), // 与 Pa·s 同量纲
  ]),
  // ---- 功率（基准 W）----
  UnitGroup('功率', [
    Unit.linear('W', 1),
    Unit.linear('kW', 1000),
    Unit.linear('MW', 1000000),
    Unit.linear('hp', 735.49875), // 米制马力
  ]),
  // ---- 流量（基准 m³/s；kg/s 按水 ρ=1000 kg/m³ 折算）----
  UnitGroup('流量', [
    Unit.linear('m³/s', 1),
    Unit.linear('m³/h', 1 / 3600),
    Unit.linear('L/min', 0.001 / 60),
    Unit.linear('L/s', 0.001),
    Unit.linear('kg/s', 0.001), // 1 kg/s 水 = 0.001 m³/s
  ]),
];
