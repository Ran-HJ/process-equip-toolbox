# Process Equip Toolbox

[简体中文](README.zh-CN.md)

A browser-based engineering toolbox that connects cooling-water heat balance, pipe-network resistance, and pump operating-point calculations. A specified heat load and water temperature rise determine the design flow. The pipe-loss model generates a system head curve, and its intersection with the supplied pump curve gives the operating point. The toolbox also supports unit conversion, wall thickness calculations for internally pressurized cylinders, and local calculation records with text export.

[Open the toolbox](https://ran-hj.github.io/process-equip-toolbox/) · [Pipe pressure loss example](https://ran-hj.github.io/process-equip-toolbox/pipe-comparison.html#elbows)

## Featured case: refrigeration test-rig cooling loop

Open **制冷实验台冷却水回路设计** from the home page. The case combines the sensible heat balance with the pump and pipe-network intersection. At a fixed 3 K water temperature rise, the 400 W baseline requires 1.9196 L/min, while the 450 W case requires 2.1596 L/min. The illustrative pump delivers 2 L/min at 6.1454 m, giving a flow-limited duty of 416.746 W. Change the increased load to test another condition, then export a TXT calculation sheet with the inputs, equations, and results. [Worked case](references/cooling-loop-design.md)

## Calculation methods

- **Pipe flow.** The Reynolds number determines the flow regime. For turbulent flow, the Haaland equation gives the Darcy friction factor as a function of Reynolds number and relative roughness. The total pressure loss is the sum of pipe friction and local losses at fittings. [Implementation](lib/utils/flow_math.dart) · [Tests](test/pipe_test.dart)
- **Cylinder wall thickness.** The allowable stress depends on the material grade, design temperature, and plate thickness range. The calculation adds the corrosion allowance to the required wall thickness, then rounds up to the next thickness in the plate series. [Material data](lib/data/gb150_data.dart) · [Implementation](lib/utils/thickness_math.dart) · [Tests](test/thickness_test.dart)

## Reference case

A 100 m pipe with a 50 mm internal diameter carries fluid at 1.5 m/s. Fluid density is 1000 kg/m³ and dynamic viscosity is 0.001005 Pa·s.

| Configuration | Pipe friction (kPa) | Local loss (kPa) | Total loss (kPa) |
|---|---:|---:|---:|
| Smooth straight pipe | 42.67 | 0.00 | 42.67 |
| Straight pipe with 0.05 mm roughness | 50.87 | 0.00 | 50.87 |
| Same rough pipe with four 90° elbows | 50.87 | 3.38 | 54.24 |

Each elbow has a loss coefficient of 0.75. Together they add 4 × 0.75 × 1000 × 1.5² / 2 = 3375 Pa. Totals are calculated before rounding. [Reference calculation](scripts/verify_acceptance.py) · [Acceptance criteria](docs/PRD.md)

**Release verification (2026-12-05).** Static analysis, 34 tests, and the Web build passed with Flutter 3.44.8 and Dart 3.12.2. Chrome reproduced all three reference values. [Release record](https://github.com/Ran-HJ/process-equip-toolbox/actions/runs/47498276062)

## Cooling-water flow and heat balance

Open **冷却水流量与热平衡** from the pipe calculator. The module uses the steady-state sensible heat balance P = ρq cₚ ΔT to size the cooling-water flow. An entered flow reading gives the water-side heat duty and its signed deviation from the reference duty. The calculated flow and water density transfer directly to the pipe calculator.

For a 400 W condenser duty and a 3 K water temperature rise, the required flow is 1.9196 L/min. At an example reading of 1.92 L/min, the water-side duty is 400.0762 W, or 0.019% above the reference. Static analysis, 36 tests, the Web build, and the Chrome calculation-to-pipe workflow passed. [Worked example](references/condenser-cooling-water.md)

## Pump and pipe-network operating point

Open **泵与管网工作点** from the pipe calculator. Enter pump data as flow–head pairs in L/min and m, one pair per line. The system curve combines the existing pipe-loss model, static head, and equipment loss scaled from a reference flow. The solver intersects the system curve with the piecewise-linear pump curve within the supplied flow range. A design flow transferred from the cooling-water calculator is available for comparison.

The refrigeration test-rig example uses a 60 kPa equipment-loss estimate at 2 L/min and an illustrative pump curve. The curves intersect at 2 L/min and 6.1454 m, above the cooling-water design flow of 1.9196 L/min. Static analysis, 38 tests, the release build, and the Chrome workflow passed. [Worked example](references/pump-working-point.md)

## Temperature-control simulation

The home page opens **温度闭环仿真**, a reduced-order coolant-tank model derived from the refrigeration test rig. It compares fixed heater power with bounded PI control after +50 W and +300 W heat-load steps. For +50 W, PI settles to within ±0.1 °C after 6038 s, with a late-window error of +0.0024 °C. For +300 W, the heater spends 13078 s at its lower limit and the late-window error is +4.1197 °C.

The Dart results agree with the MATLAB reference. Static analysis, 40 tests, and the Web release build passed. [Model and worked cases](references/temperature-control.md) · [MATLAB verification](scripts/verify_temperature_control.m)

## Run locally

```sh
flutter pub get
flutter analyze
flutter test
python scripts/verify_acceptance.py
flutter run -d chrome
```

The GitHub Pages build uses `flutter build web --release --base-href /process-equip-toolbox/`. [Deployment workflow](.github/workflows/deploy.yml)
