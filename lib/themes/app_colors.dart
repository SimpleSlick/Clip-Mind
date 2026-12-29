import 'package:material_ui/material_ui.dart';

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

  final Color glassTop;
  final Color glassBottom;
  final Color glassRim;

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
    required this.glassTop,
    required this.glassBottom,
    required this.glassRim,
  });

  static const Palette = <Color>[
    Color(0xFF4DA3FF),
    Color(0xFFE8B558),
    Color(0xFFE08A7A),
    Color(0xFF93C492),
    Color(0xFFAE9BE0),
  ];

  static const dark = AppColors(
    background: Color(0xFF03060D),
    sidebar: Color(0xFF060E1C),
    surface: Color(0xFF0A1830),
    surfaceHover: Color(0xFF102544),
    border: Color(0xFF1B3A66),
    textPrimary: Color(0xFFEAF3FF),
    textSecondary: Color(0xFF8FA9C9),
    accent: Color(0xFF5EB1FF),
    accentSoft: Color(0xFF12325E),
    onAccent: Color(0xFF04101F),
    danger: Color(0xFFE08A7A),
    success: Color(0xFF93C492),
    warning: Color(0xFFE8B558),
    glass: Color(0x261E5FB8),
    glassBorder: Color(0x664DA3FF),
    glassHighlight: Color(0x8CD6F2FF),
    glow: Color(0x4D4DA3FF),
    glassTop: Color(0x4D2E7FE8),
    glassBottom: Color(0x0D04122E),
    glassRim: Color(0xB39FE8FF),
  );

  static const light = AppColors(
    background: Color(0xFFEDF3FC),
    sidebar: Color(0xFFDCE9FA),
    surface: Color(0xFFFFFFFF),
    surfaceHover: Color(0xFFCDE0F8),
    border: Color(0xFFA9C6EC),
    textPrimary: Color(0xFF0A1B33),
    textSecondary: Color(0xFF4E6A8F),
    accent: Color(0xFF1F6FD6),
    accentSoft: Color(0xFFCFE5FC),
    onAccent: Color(0xFFFFFFFF),
    danger: Color(0xFFBE6050),
    success: Color(0xFF639563),
    warning: Color(0xFFC2943A),
    glass: Color(0x4DFFFFFF),
    glassBorder: Color(0x994DA3FF),
    glassHighlight: Color(0xCCFFFFFF),
    glow: Color(0x404DA3FF),
    glassTop: Color(0x99FFFFFF),
    glassBottom: Color(0x33BFE2FF),
    glassRim: Color(0xCCFFFFFF),
  );

  static AppColors of(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark ? dark : light;
  }
}