import 'dart:ui';

import 'package:material_ui/material_ui.dart';

class GlassPanel extends StatelessWidget {
  final Widget child;
  final double radius;
  final double blur;
  final EdgeInsetsGeometry padding;

  const GlassPanel({
    super.key,
    required this.child,
    this.radius = 24,
    this.blur = 18,
    this.padding = EdgeInsets.zero,
  });

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(radius);
    return ClipRRect(
      borderRadius: r,
      child: BackdropFilter(
        filter: ImageFilter.compose(
          outer: const ColorFilter.matrix(_saturationMatrix),
          inner: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        ),
        child: CustomPaint(
          painter: _GlassPanePainter(radius: radius),
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }

  static const _saturationMatrix = <double>[1.413, -0.276, -0.137, 0, 0, -0.187, 1.324, -0.137, 0, 0, -0.187, -0.276, 1.463, 0, 0, 0, 0, 0, 1, 0];
}

class _GlassPanePainter extends CustomPainter {
  final double radius;
  _GlassPanePainter({required this.radius});

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(rect, Radius.circular(radius));

    // barely tint
    canvas.drawRRect(
      rrect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withValues(alpha: 0.10),
            Colors.white.withValues(alpha: 0.03),
            Colors.white.withValues(alpha: 0.06),
          ],
          stops: const [0, 0.5, 1],
        ).createShader(rect),
    );

    // inner shadow: dark line just inside rim = thickness
    canvas.drawRRect(
      rrect.deflate(2),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..color = Colors.black.withValues(alpha: 0.18)
        ..maskFilter = const MaskFilter.blur(BlurStyle.inner, 4),
    );

    // bright: top-left + bottom-right
    // dimmer: top-right + bottom-left
    canvas.drawRRect(
      rrect.deflate(0.75),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..shader = SweepGradient(
          center: Alignment.center,
          colors: [
            Colors.white.withValues(alpha: 0.85),
            Colors.white.withValues(alpha: 0.15),
            Colors.white.withValues(alpha: 0.70),
            Colors.white.withValues(alpha: 0.15),
            Colors.white.withValues(alpha: 0.85),
          ],
          stops: const [0, 0.25, 0.5, 0.75, 1],
        ).createShader(rect),
    );

    // sheen
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 0, size.width, size.height * 0.35),
        Radius.circular(radius),
      ),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.white.withValues(alpha: 0.02),
            Colors.white.withValues(alpha: 0),
          ],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(_GlassPanePainter old) => old.radius != radius;
}
