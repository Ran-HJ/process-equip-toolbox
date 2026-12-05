# 过控工程工具箱

[English](README.md)

工具箱将冷却水热平衡、管网阻力和泵工作点连成一条计算链。由热负荷和水温升反算设计流量，复用管道压降模型生成管网扬程曲线，再与输入的泵曲线求交，得到工作流量和扬程。工具箱还支持单位换算、内压圆筒壁厚计算和本地计算记录导出。

[打开工具箱](https://ran-hj.github.io/process-equip-toolbox/) · [管道压降对照算例](https://ran-hj.github.io/process-equip-toolbox/pipe-comparison.html#elbows)

## 完整算例：制冷实验台冷却水回路设计

从首页打开算例，联立水侧显热平衡和泵与管网工作点。在固定 3 K 水温升下，400 W 基准工况需要 1.9196 L/min，450 W 增负荷工况需要 2.1596 L/min。演示泵的工作点为 2 L/min、6.1454 m，对应流量约束下的热负荷上限 416.746 W。修改增负荷可比较其他工况，并导出含输入、公式和结果的 TXT 计算书。[算例与复算过程](references/cooling-loop-design.md)

## 计算方法

- **管道压降**　根据雷诺数判定流态。湍流工况采用 Haaland 公式，由雷诺数和相对粗糙度求达西摩擦系数。沿程压降与各管件的局部压降之和为总压降。[计算实现](lib/utils/flow_math.dart) · [测试用例](test/pipe_test.dart)
- **圆筒壁厚**　按材料牌号、设计温度和板厚区间查取许用应力。计算厚度加上腐蚀裕量得到设计厚度，再按钢板厚度序列向上圆整，给出推荐名义厚度。[材料数据](lib/data/gb150_data.dart) · [计算实现](lib/utils/thickness_math.dart) · [测试用例](test/thickness_test.dart)

## 管道压降对照算例

管长 100 m，内径 50 mm，流速 1.5 m/s，流体密度 1000 kg/m³，动力黏度 0.001005 Pa·s。

| 工况 | 沿程压降（kPa） | 局部压降（kPa） | 总压降（kPa） |
|---|---:|---:|---:|
| 光滑直管 | 42.67 | 0.00 | 42.67 |
| 粗糙度为 0.05 mm 的直管 | 50.87 | 0.00 | 50.87 |
| 同一粗糙管加四个 90° 弯头 | 50.87 | 3.38 | 54.24 |

每个弯头的局部阻力系数取 0.75，四个弯头产生的压降为 4 × 0.75 × 1000 × 1.5² / 2 = 3375 Pa。总压降按未舍入值计算。[参考验算](scripts/verify_acceptance.py) · [验收用例](docs/PRD.md)

**发布验证（2026-12-05）**　在 Flutter 3.44.8、Dart 3.12.2 环境下，静态检查、34 项测试和 Web 构建均通过。Chrome 实测的三组压降与表中数值一致。[发布记录](https://github.com/Ran-HJ/process-equip-toolbox/actions/runs/47498276062)

## 冷却水流量与热平衡

从管道页进入「冷却水流量与热平衡」。模块按稳态显热平衡 P = ρq cₚ ΔT 反算所需流量。输入流量读数后，可求水侧吸热量及其相对参考热负荷的有符号偏差。所需流量和水密度可直接带入管道页。

冷凝热负荷为 400 W、水温升为 3 K 时，所需流量为 1.9196 L/min。以 1.92 L/min 为示例读数，水侧吸热量为 400.0762 W，比参考值高 0.019%。静态检查、36 项测试、Web 构建及 Chrome 中从算例到管道压降的流程均通过。[算例与复算过程](references/condenser-cooling-water.md)

## 泵与管网工作点

从管道页进入「泵与管网工作点」。泵数据每行输入一组流量和扬程，单位分别为 L/min 和 m。管网曲线由管道压降、静扬程和按参考流量折算的设备压降组成。在泵数据覆盖的流量区间内，对泵扬程进行分段线性插值并求交。冷却水模块带回的设计流量用于判断工作点是否达到流量需求。

制冷实验台算例采用 2 L/min 时 60 kPa 的设备压降估算值和演示泵曲线，得到工作点 2 L/min、6.1454 m，高于冷却水设计流量 1.9196 L/min。静态检查、38 项测试、Web 发布构建和 Chrome 操作流程均通过。[算例与复算过程](references/pump-working-point.md)

## 温度闭环仿真

从首页进入「温度闭环仿真」。模块采用制冷实验台的载冷剂槽降阶模型，在 +50 W 和 +300 W 热负荷阶跃下，对比恒定加热功率与带限幅的 PI 控制。+50 W 工况下，PI 于 6038 s 后保持在设定值 ±0.1 ℃ 内，末段偏差为 +0.0024 ℃。+300 W 工况下，加热器累计在下限饱和 13078 s，末段偏差为 +4.1197 ℃。

Dart 与 MATLAB 复算结果一致，静态检查、40 项测试和 Web 发布构建均通过。[模型与算例](references/temperature-control.md) · [MATLAB 复算脚本](scripts/verify_temperature_control.m)

## 本地运行

```sh
flutter pub get
flutter analyze
flutter test
python scripts/verify_acceptance.py
flutter run -d chrome
```

GitHub Pages 构建命令为 `flutter build web --release --base-href /process-equip-toolbox/`。[部署配置](.github/workflows/deploy.yml)
