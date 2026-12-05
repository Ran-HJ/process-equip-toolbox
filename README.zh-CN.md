# 过控工程工具箱

[English](README.md)

工具箱支持单位换算、管道压降和内压圆筒壁厚计算。计算记录保存在浏览器本地，可导出为文本计算书。

[打开工具箱](https://ran-hj.github.io/process-equip-toolbox/) · [管道压降对照算例](https://ran-hj.github.io/process-equip-toolbox/pipe-comparison.html#elbows)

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

## 本地运行

```sh
flutter pub get
flutter analyze
flutter test
python scripts/verify_acceptance.py
flutter run -d chrome
```

GitHub Pages 构建命令为 `flutter build web --release --base-href /process-equip-toolbox/`。[部署配置](.github/workflows/deploy.yml)
