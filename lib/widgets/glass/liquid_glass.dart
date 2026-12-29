import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../../themes/app_colors.dart';

class LiquidGlass extends StatelessWidget {
  final Widget child;
  final double radius;
  final EdgeInsetsGeometry padding;

  /// 0..1 position of the top flare along the width
  final double topFlareX;

  /// 0..1 position of the bottom flare along the width
  final double bottomFlareX;

  const LiquidGlass({
    super.key,
    required this.child,
    this.radius = 16,
    this.padding = EdgeInsets.zero,
    this.topFlareX = 0.32,
    this.bottomFlareX = 0.68,
  });

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final r = BorderRadius.circular(radius);

    return ClipRRect(
      borderRadius: r,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: CustomPaint(
          painter: _LiquidGlassPainter(
            colors: colors,
            radius: radius,
            topFlareX: topFlareX,
            bottomFlareX: bottomFlareX,
          ),
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

class _LiquidGlassPainter extends CustomPainter {
  final AppColors colors;
  final double radius;
  final double topFlareX;
  final double bottomFlareX;

  _LiquidGlassPainter({
    required this.colors,
    required this.radius,
    required this.topFlareX,
    required this.bottomFlareX,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(rect, Radius.circular(radius));

    // 1. fill: bright top-left corner, near-black bottom-right
    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          colors.glassTop,
          colors.glass,
          colors.glassBottom,
        ],
        stops: const [0, 0.4, 1],
      ).createShader(rect);
    canvas.drawRRect(rrect, fillPaint);

    // 2. inner edge glow, faint, hugging inside of border
    final innerPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..color = colors.accent.withValues(alpha: 0.10)
      ..maskFilter = const MaskFilter.blur(BlurStyle.inner, 6);
    canvas.drawRRect(rrect.deflate(3), innerPaint);

    // 3. thin dim rim, brighter at top-left, dimmer bottom-right
    final rimPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          colors.glassRim,
          colors.glassBorder,
          colors.glassBorder.withValues(alpha: 0.35),
        ],
        stops: const [0, 0.5, 1],
      ).createShader(rect);
    canvas.drawRRect(rrect.deflate(0.5), rimPaint);

    // 4. flare spots: white core + horizontal streak + halo
    _flare(canvas, Offset(size.width * topFlareX, 0), size.width);
    _flare(canvas, Offset(size.width * bottomFlareX, size.height), size.width);
  }

  void _flare(Canvas canvas, Offset center, double width) {
    final streakW = width * 0.55;

    // halo
    final halo = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFFBFE9FF).withValues(alpha: 0.55),
          const Color(0xFF4DA3FF).withValues(alpha: 0),
        ],
      ).createShader(
        Rect.fromCenter(center: center, width: streakW, height: 26),
      );
    canvas.drawOval(
      Rect.fromCenter(center: center, width: streakW, height: 26),
      halo,
    );

    // horizontal light streak along the border
    final streak = Paint()
      ..shader = LinearGradient(
        colors: [
          Colors.transparent,
          const Color(0xFF9FE8FF),
          Colors.white,
          const Color(0xFF9FE8FF),
          Colors.transparent,
        ],
        stops: const [0, 0.35, 0.5, 0.65, 1],
      ).createShader(
        Rect.fromCenter(center: center, width: streakW, height: 2),
      )
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.2);
    canvas.drawRect(
      Rect.fromCenter(center: center, width: streakW, height: 2),
      streak,
    );

    // white hot core
    final core = Paint()
      ..color = Colors.white
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.5);
    canvas.drawOval(
      Rect.fromCenter(center: center, width: 34, height: 4),
      core,
    );
  }

  @override
  bool shouldRepaint(_LiquidGlassPainter old) =>
      old.colors != colors || old.radius != radius;
}