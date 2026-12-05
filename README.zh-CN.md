# 过控工程工具箱

[English](README.md)

过控工程工具箱面向过程装备与控制工程课程，支持单位换算、内压圆筒壁厚计算和管道压降计算。计算记录保存在浏览器本地，可导出为文本计算书。

[打开工具箱](https://ran-hj.github.io/process-equip-toolbox/) · [管道压降对照算例](https://ran-hj.github.io/process-equip-toolbox/pipe-comparison.html#elbows)

## 计算方法

- **管道压降**　根据雷诺数判定流态。湍流工况采用 Haaland 公式，由雷诺数和相对粗糙度求达西摩擦系数。沿程压降与各管件的局部压降之和为总压降。[计算实现](lib/utils/flow_math.dart) · [测试用例](test/pipe_test.dart)
- **圆筒壁厚**　按材料牌号、设计温度和板厚区间查取许用应力。计算厚度加上腐蚀裕量得到设计厚度，再按钢板厚度序列向上圆整，给出推荐名义厚度。[材料数据](lib/data/gb150_data.dart) · [计算实现](lib/utils/thickness_math.dart) · [测试用例](test/thickness_test.dart)

## 管道压降对照算例

管长 100 m，内径 50 mm，流速 1.5 m/s，流体密度 1000 kg/m³，动力黏度 0.001005 Pa·s。保持上述条件相同，依次改变管壁粗糙度和弯头数量，分别考察两者对总压降的影响。

| 工况 | 沿程压降（kPa） | 局部压降（kPa） | 总压降（kPa） |
|---|---:|---:|---:|
| 光滑直管 | 42.67 | 0.00 | 42.67 |
| 粗糙度为 0.05 mm 的直管 | 50.87 | 0.00 | 50.87 |
| 同一粗糙管加四个 90° 弯头 | 50.87 | 3.38 | 54.24 |

四个弯头的局部压降为 3.375 kPa。表中各列均由未舍入的计算值独立取至小数点后两位。[参考验算](scripts/verify_acceptance.py) · [验收用例](docs/PRD.md)

2026 年 12 月 5 日发布版本通过静态检查、全部 34 项测试及 Web 构建，验证环境为 Flutter 3.44.8 和 Dart 3.12.2。通过 Chrome 从线上管道页进入算例，三种工况的读数均与参考验算一致。[发布记录](https://github.com/Ran-HJ/process-equip-toolbox/actions/runs/47498276062)

## 本地运行

```sh
flutter pub get
flutter analyze
flutter test
python scripts/verify_acceptance.py
flutter run -d chrome
```

GitHub Pages 构建命令为 `flutter build web --release --base-href /process-equip-toolbox/`。[部署配置](.github/workflows/deploy.yml)
