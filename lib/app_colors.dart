import 'package:flutter/material.dart';

/// 全局配色（PRD §2 视觉风格）
abstract final class AppColors {
  /// 主色（Material 蓝）
  static const Color primary = Color(0xFF1565C0);

  /// 页面背景
  static const Color background = Color(0xFFFAFAFA);

  /// 卡片背景
  static const Color card = Color(0xFFFFFFFF);

  /// 主文字
  static const Color textMain = Color(0xFF212121);

  /// 辅助文字
  static const Color textSub = Color(0xFF757575);

  /// 错误提示
  static const Color error = Color(0xFFD32F2F);

  /// 结果卡片底色（浅蓝）
  static const Color resultBg = Color(0xFFE3F2FD);
}
