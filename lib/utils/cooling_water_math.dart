/// 水侧稳态显热计算，热量以 W 计、流量以 m³/h 计。
({double flowM3h, double? waterDutyW, double? deviationPercent})?
calcCoolingWater({
  required double dutyW,
  required double inletC,
  required double outletC,
  required double density,
  required double specificHeat,
  double? measuredLMin,
}) {
  final rise = outletC - inletC;
  if (![dutyW, rise, density, specificHeat].every((x) => x.isFinite && x > 0) ||
      (measuredLMin != null && (!measuredLMin.isFinite || measuredLMin < 0))) {
    return null;
  }
  final factor = density * specificHeat * rise;
  final flow = dutyW / factor * 3600;
  final waterDuty = measuredLMin == null ? null : factor * measuredLMin / 60000;
  final deviation = waterDuty == null ? null : (waterDuty / dutyW - 1) * 100;
  if (!flow.isFinite ||
      flow <= 0 ||
      waterDuty?.isFinite == false ||
      deviation?.isFinite == false) {
    return null;
  }
  return (flowM3h: flow, waterDutyW: waterDuty, deviationPercent: deviation);
}
