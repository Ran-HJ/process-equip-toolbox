import 'cooling_water_math.dart';
import 'format_num.dart';
import 'pump_math.dart';

/// 制冷实验台的简化设计工况，泵曲线为演示数据。
class CoolingLoopCase {
  static const baselineWatts = 400.0;
  static const inletC = 25.0;
  static const outletC = 28.0;
  static const density = 997.0;
  static const specificHeat = 4180.0;
  static const network = PipeNetwork(20, 10, density, 0.001005, 0.05, 0);
  static const pump = <HeadPoint>[
    (flow: 0, head: 8.1454324734),
    (flow: 2, head: 6.1454324734),
    (flow: 4, head: 4.1454324734),
  ];

  static final workingPoint = findWorkingPoints(
    pump,
    (flow) => network.head(flow, 0, 60, 2),
    [network.flowAtRe(2300), network.flowAtRe(4000)],
  ).single;

  static double get limitWatts =>
      density * (workingPoint.flow / 60000) * specificHeat * (outletC - inletC);

  static double requiredFlow(double watts) =>
      calcCoolingWater(
        dutyW: watts,
        inletC: inletC,
        outletC: outletC,
        density: density,
        specificHeat: specificHeat,
      )!.flowM3h *
      1000 /
      60;

  // 容许曲线求交的浮点误差，使 416.746 W 的临界输入判为满足。
  static bool meetsDemand(double watts) => watts - limitWatts <= 1e-8;

  static String report(double increasedWatts) {
    final point = workingPoint;
    String row(double watts) {
      final flow = requiredFlow(watts);
      return '${formatNum(watts)} W | ${formatNum(flow)} L/min | ${formatNum(point.flow)} L/min | '
          '${formatNum(point.flow - flow)} L/min | ${meetsDemand(watts) ? '满足' : '不足'}';
    }

    return '''
制冷实验台冷却水回路设计

输入与来源
水温：$inletC ℃ → $outletC ℃；ρ = $density kg/m³；cp = $specificHeat J/(kg·K)
管径 20 mm；管长 10 m；μ = 0.001005 Pa·s；粗糙度 0.05 mm；Σζ = 0
静扬程 0 m；设备压降在 2 L/min 时估算为 60 kPa，按流量平方缩放
泵曲线（L/min, m）：${pump.map((p) => '(${p.flow}, ${p.head})').join('、')}
来源：制冷实验台水侧设计核算；泵曲线为构造的演示数据。
参考：https://github.com/Ran-HJ/process-equip-toolbox/blob/v1.0.0/references/cooling-loop-design.md

复算步骤（q 以 L/min 计）
q需 = 60000 P / [ρ cp (Tout − Tin)]
v = 4(q / 60000) / (π d²)，d 以 m 计；Re = ρvd/μ
λ：Re < 2300 取 64/Re；2300–4000 取 0.03；Re > 4000 采用 Haaland
Haaland：1/√λ = −1.8 log10[(ε/(3.7d))^1.11 + 6.9/Re]
Δp管 = (λL/d + Σζ)ρv²/2；Δp设备 = 60000(q/2)² Pa
H管网 = (Δp管 + Δp设备)/(ρ × 9.80665)
在泵曲线数据范围内作分段线性插值，与管网曲线求交。
工作点：${formatNum(point.flow)} L/min，${formatNum(point.head)} m
临界热负荷 = ρ(q工作/60000)cp(Tout − Tin) ≈ ${formatNum(limitWatts)} W

热负荷 | 所需流量 | 工作流量 | 流量余量 | 结论
${row(baselineWatts)}
${row(increasedWatts)}
${row(limitWatts)}
''';
  }
}
