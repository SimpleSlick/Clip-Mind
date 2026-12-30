import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

class GlassPanel extends StatelessWidget {
  final Widget child;
  final double radius;

  /// Live blur of what's behind. Expensive, so only turn it on for glass that
  /// floats over moving content (dialogs, menus).
  final bool backdrop;

  // decides whether it looks frosted or liquid (used when backdrop is true)
  final double blur;

  /// Darkening behind the content so white text stays readable. 0 = none.
  final double dim;
  final EdgeInsetsGeometry padding;

  const GlassPanel({
    super.key,
    required this.child,
    this.radius = 24,
    this.blur = 2,
    this.dim = 0.12,
    this.padding = EdgeInsets.zero,
    this.backdrop = false,
  });

  @override
  Widget build(BuildContext context) {
    Widget pane = CustomPaint(
      painter: _GlassPanePainter(radius: radius, dim: dim),
      child: Padding(padding: padding, child: child),
    );

    if (backdrop) {
      pane = BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: pane,
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: pane,
    );
  }
}

class _GlassPanePainter extends CustomPainter {
  final double radius;
  final double dim;
  const _GlassPanePainter({required this.radius, required this.dim});

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    // Limit the radius so pills (radius: 999) keep a true outline
    final r = radius.clamp(0.0, size.shortestSide / 2).toDouble();
    final rrect = RRect.fromRectAndRadius(rect, Radius.circular(r));

    canvas.drawRRect(
      rrect,
      Paint()..color = Colors.black.withValues(alpha: dim),
    );

    // Soft light gathered along the edge, which reads as thickness
    canvas.drawRRect(
      rrect.deflate(3),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..color = Colors.white.withValues(alpha: 0.03),
    );

    // Hairline rim: catches light top-left and bottom-right, nearly gone between
    canvas.drawRRect(
      rrect.deflate(0.4),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withValues(alpha: 0.32),
            Colors.white.withValues(alpha: 0.05),
            Colors.white.withValues(alpha: 0.03),
            Colors.white.withValues(alpha: 0.20),
          ],
          stops: const [0, 0.3, 0.7, 1],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(_GlassPanePainter old) =>
      old.radius != radius || old.dim != dim;
}