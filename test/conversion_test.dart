import 'package:flutter_test/flutter_test.dart';

import 'package:process_equip_toolbox/data/conversion_data.dart';
import 'package:process_equip_toolbox/utils/format_num.dart';

void main() {
  group('单位换算数据表（PRD §3.2）', () {
    /// 取类别
    UnitGroup group(String name) =>
        conversionGroups.firstWhere((g) => g.name == name);

    /// 把 [value]（单位 [from]）换算成 [to] 单位的值
    double convert(UnitGroup g, String from, String to, double value) {
      final fromUnit = g.units.firstWhere((u) => u.name == from);
      final toUnit = g.units.firstWhere((u) => u.name == to);
      return toUnit.fromBase(fromUnit.toBase(value));
    }

    test('验收用例：100 kPa -> 0.1 MPa / 1 bar / 0.987 atm / 14.5 psi / 750 mmHg', () {
      final g = group('压力');
      expect(convert(g, 'kPa', 'MPa', 100), closeTo(0.1, 1e-9));
      expect(convert(g, 'kPa', 'bar', 100), closeTo(1.0, 1e-9));
      expect(convert(g, 'kPa', 'atm', 100), closeTo(0.987, 1e-3));
      expect(convert(g, 'kPa', 'psi', 100), closeTo(14.5, 1e-1));
      expect(convert(g, 'kPa', 'mmHg', 100), closeTo(750, 1e-0));
    });

    test('温度非比例换算：0℃ = 32℉ = 273.15K', () {
      final g = group('温度');
      expect(convert(g, '℃', 'K', 0), closeTo(273.15, 1e-9));
      expect(convert(g, '℃', '℉', 0), closeTo(32.0, 1e-9));
      expect(convert(g, '℃', '℉', 100), closeTo(212.0, 1e-9));
      expect(convert(g, '℉', '℃', 32), closeTo(0.0, 1e-9));
      expect(convert(g, 'K', '℃', 373.15), closeTo(100.0, 1e-9));
    });

    test('粘度：1 Pa·s = 1000 mPa·s = 1000 cP = 10 P', () {
      final g = group('粘度');
      expect(convert(g, 'Pa·s', 'mPa·s', 1), closeTo(1000, 1e-9));
      expect(convert(g, 'Pa·s', 'cP', 1), closeTo(1000, 1e-9));
      expect(convert(g, 'Pa·s', 'P', 1), closeTo(10, 1e-9));
    });

    test('功率：1 kW = 1000 W = 0.001 MW = 1.3596 hp', () {
      final g = group('功率');
      expect(convert(g, 'kW', 'W', 1), closeTo(1000, 1e-9));
      expect(convert(g, 'kW', 'MW', 1), closeTo(0.001, 1e-9));
      expect(convert(g, 'kW', 'hp', 1), closeTo(1.3596, 1e-4));
    });

    test('流量：1 m³/s = 3600 m³/h = 60000 L/min', () {
      final g = group('流量');
      expect(convert(g, 'm³/s', 'm³/h', 1), closeTo(3600, 1e-9));
      expect(convert(g, 'm³/s', 'L/min', 1), closeTo(60000, 1e-6));
      expect(convert(g, 'm³/s', 'L/s', 1), closeTo(1000, 1e-9));
    });
  });

  group('formatNum（PRD §5 浮点显示）', () {
    test('消除长尾巴', () {
      expect(formatNum(6.8700000000000005), '6.87');
      expect(formatNum(0.1), '0.1');
      expect(formatNum(100), '100');
      expect(formatNum(100.0), '100');
    });

    test('保留 4 位小数，去尾零', () {
      expect(formatNum(0.986923), '0.9869');
      expect(formatNum(14.5038), '14.5038');
      expect(formatNum(750.061), '750.061');
    });

    test('负数与零', () {
      expect(formatNum(0), '0');
      expect(formatNum(-3.5), '-3.5');
      expect(formatNum(-0.0), '0');
    });
  });
}
