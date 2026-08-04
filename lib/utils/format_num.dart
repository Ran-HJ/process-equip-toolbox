import 'dart:math' as math;

/// 浮点显示格式化（PRD §5）
/// 最多保留 [decimals] 位小数，去掉多余尾零，避免 6.8700000000000005 长尾巴。
/// 注意：只用于【显示】，所有判断一律用原始 double 值。
String formatNum(double v, [int decimals = 4]) {
  // 接近 0 的小数直接显示 0（顺便消掉 -0.0）
  if (v.abs() < 0.5 * math.pow(0.1, decimals)) {
    return '0';
  }
  var s = v.toStringAsFixed(decimals);
  // 去尾零：6.8700 -> 6.87；100.0000 -> 100
  if (s.contains('.')) {
    s = s.replaceAll(RegExp(r'0+$'), '');
    s = s.replaceAll(RegExp(r'\.$'), '');
  }
  return s;
}
