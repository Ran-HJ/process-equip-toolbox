import 'dart:math' as math;

typedef TemperatureRun = ({
  List<double> temperature,
  List<double> power,
  int? settlingSeconds,
  double lateError,
  List<({int start, int end})> saturation,
});

const temperatureTarget = -4.0;
const temperatureRunSeconds = 14400;

/// 载冷剂槽显热平衡，固定蒸发温度，显式欧拉步长 1 s。
TemperatureRun simulateTemperature(double loadW, {required bool closedLoop}) {
  const heatCapacity = 0.005 * 1035 * 3750 + 2000;
  const flowCapacity = 250 / 3;
  const ambientConductance = 0.4575;
  final exchanger = flowCapacity * (1 - math.exp(-39.17 / flowCapacity));
  final beta = 1 - exchanger / flowCapacity;
  final base =
      (exchanger * (temperatureTarget + 10) -
              ambientConductance * (22 - temperatureTarget)) /
          beta -
      10;
  final temperature = [temperatureTarget];
  final power = <double>[];
  final saturation = <({int start, int end})>[];
  int? saturationStart;
  var integral = 0.0;
  var lastOutside = -1;
  for (var t = 0; t < temperatureRunSeconds; t++) {
    final current = temperature.last;
    final error = temperatureTarget - current;
    final raw = closedLoop ? base + 30 * error + 0.03 * integral : base;
    final output = raw.clamp(0.0, 500.0);
    power.add(output);
    if (closedLoop &&
        (raw == output || (raw < 0 && error > 0) || (raw > 500 && error < 0))) {
      integral += error;
    }
    if (output == 0 || output == 500) {
      saturationStart ??= t;
    } else if (saturationStart != null) {
      saturation.add((start: saturationStart, end: t));
      saturationStart = null;
    }
    final netPower =
        beta * (output + 10) +
        ambientConductance * (22 - current) +
        loadW -
        exchanger * (current + 10);
    temperature.add(current + netPower / heatCapacity);
    if ((temperature.last - temperatureTarget).abs() > 0.1) lastOutside = t + 1;
  }
  if (saturationStart != null) {
    saturation.add((start: saturationStart, end: temperatureRunSeconds));
  }
  return (
    temperature: temperature,
    power: power,
    settlingSeconds: lastOutside == temperatureRunSeconds
        ? null
        : lastOutside + 1,
    lateError:
        temperature
            .skip(temperature.length - 600)
            .fold(0.0, (sum, t) => sum + (t - temperatureTarget)) /
        600,
    saturation: saturation,
  );
}
