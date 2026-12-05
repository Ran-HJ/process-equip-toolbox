# Process Equip Toolbox

[简体中文](README.zh-CN.md)

Process Equip Toolbox is a browser-based calculator for process equipment and control engineering coursework. It supports unit conversion, wall thickness calculations for internally pressurized cylinders, and pipe pressure loss calculations. Calculation records are stored locally and can be exported as text.

[Open the toolbox](https://ran-hj.github.io/process-equip-toolbox/) · [Pipe pressure loss example](https://ran-hj.github.io/process-equip-toolbox/pipe-comparison.html#elbows)

## Calculation methods

- **Pipe flow.** The Reynolds number determines the flow regime. For turbulent flow, the Haaland equation gives the Darcy friction factor as a function of Reynolds number and relative roughness. The total pressure loss is the sum of pipe friction and local losses at fittings. [Implementation](lib/utils/flow_math.dart) · [Tests](test/pipe_test.dart)
- **Cylinder wall thickness.** The allowable stress depends on the material grade, design temperature, and plate thickness range. The calculation adds the corrosion allowance to the required wall thickness, then rounds up to the next thickness in the plate series. [Material data](lib/data/gb150_data.dart) · [Implementation](lib/utils/thickness_math.dart) · [Tests](test/thickness_test.dart)

## Reference case

A 100 m pipe with a 50 mm internal diameter carries fluid at 1.5 m/s. Fluid density is 1000 kg/m³ and dynamic viscosity is 0.001005 Pa·s. Holding these quantities fixed isolates the contributions of wall roughness and fittings.

| Configuration | Pipe friction (kPa) | Local loss (kPa) | Total loss (kPa) |
|---|---:|---:|---:|
| Smooth straight pipe | 42.67 | 0.00 | 42.67 |
| Straight pipe with 0.05 mm roughness | 50.87 | 0.00 | 50.87 |
| Same rough pipe with four 90° elbows | 50.87 | 3.38 | 54.24 |

The four elbows contribute 3.375 kPa before rounding. Each column is rounded independently from the underlying calculation. [Reference calculation](scripts/verify_acceptance.py) · [Acceptance criteria](docs/PRD.md)

The December 5, 2026 release passed static analysis, all 34 release tests, and a Web build with Flutter 3.44.8 and Dart 3.12.2. All three configurations were verified in Chrome through the published pipe calculator. [Release record](https://github.com/Ran-HJ/process-equip-toolbox/actions/runs/47498276062)

## Run locally

```sh
flutter pub get
flutter analyze
flutter test
python scripts/verify_acceptance.py
flutter run -d chrome
```

The GitHub Pages build uses `flutter build web --release --base-href /process-equip-toolbox/`. [Deployment workflow](.github/workflows/deploy.yml)
