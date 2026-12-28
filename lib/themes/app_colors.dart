import 'package:flutter/material.dart';

class AppColors {
  final Color background;
  final Color sidebar;
  final Color surface;
  final Color surfaceHover;
  final Color border;
  final Color textPrimary;
  final Color textSecondary;
  final Color accent;
  final Color accentSoft;
  final Color onAccent;
  final Color danger;
  final Color success;
  final Color warning;

  final Color glass;
  final Color glassBorder;
  final Color glassHighlight;
  final Color glow;

  const AppColors({
    required this.background,
    required this.sidebar,
    required this.surface,
    required this.surfaceHover,
    required this.border,
    required this.textPrimary,
    required this.textSecondary,
    required this.accent,
    required this.accentSoft,
    required this.onAccent,
    required this.danger,
    required this.success,
    required this.warning,
    required this.glass,
    required this.glassBorder,
    required this.glassHighlight,
    required this.glow,
  });

  static const Palette = <Color>[
    Color(0xFF00F0B5),
    Color(0xFFFFC145),
    Color(0xFFD76A03),
    Color(0xFF72B01D),
    Color(0xFFE9E6FF),
  ];

  static const dark = AppColors(
    background: Color(0xFF071210),
    sidebar: Color(0xFF0A1A16),
    surface: Color(0xFF0F211C),
    surfaceHover: Color(0xFF16302A),
    border: Color(0xFF1E4038),
    textPrimary: Color(0xFFFFFDF7),
    textSecondary: Color(0xFF93B3AA),
    accent: Color(0xFF00F0B5),
    accentSoft: Color(0xFF063F31),
    onAccent: Color(0xFF03211A),
    danger: Color(0xFFD76A03),
    success: Color(0xFF72B01D),
    warning: Color(0xFFFFC145),
    glass: Color(0x1A00F0B5),
    glassBorder: Color(0x3300F0B5),
    glassHighlight: Color(0x14E9E6FF),
    glow: Color(0x4000F0B5),
  );

  static const light = AppColors(
    background: Color(0xFFFFFDF7),
    sidebar: Color(0xFFF3F1E9),
    surface: Color(0xFFFFFFFF),
    surfaceHover: Color(0xFFE9E6FF),
    border: Color(0xFFDDD8C8),
    textPrimary: Color(0xFF0B1F1A),
    textSecondary: Color(0xFF5E726C),
    accent: Color(0xFF00A67E),
    accentSoft: Color(0xFFD9FFF3),
    onAccent: Color(0xFFFFFFFF),
    danger: Color(0xFFD76A03),
    success: Color(0xFF72B01D),
    warning: Color(0xFFFFC145),
    glass: Color(0x1A00F0B5),
    glassBorder: Color(0x3300A67E),
    glassHighlight: Color(0x80E9E6FF),
    glow: Color(0x3300F0B5),
  );

  static AppColors of(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark ? dark : light;
  }
}
