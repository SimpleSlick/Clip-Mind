import 'package:material_ui/material_ui.dart';

/// Static aurora background. No animation, paints once.
/// Colors frozen from previous animated version.
class AuroraBackground extends StatelessWidget {
  const AuroraBackground({super.key});

  @override
  Widget build(BuildContext context) {
    return const RepaintBoundary(
      child: CustomPaint(
        painter: _AuroraPainter(),
        size: Size.infinite,
      ),
    );
  }
}

class _AuroraPainter extends CustomPainter {
  const _AuroraPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;

    // base: deep monochromatic blue
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0C1B33), Color(0xFF03060D), Color(0xFF060E20)],
          stops: [0, 0.55, 1],
        ).createShader(rect),
    );

    // frozen color blobs: cx, cy, radiusFactor, color, alpha
    _blob(canvas, size, 0.18, 0.12, 0.38, const Color(0xFF2E7FE8), 0.75);
    _blob(canvas, size, 0.85, 0.18, 0.32, const Color(0xFF6FD3FF), 0.55);
    _blob(canvas, size, 0.78, 0.85, 0.36, const Color(0xFF7A5FE0), 0.60);
    _blob(canvas, size, 0.25, 0.90, 0.34, const Color(0xFF1F6FD6), 0.65);
    _blob(canvas, size, 0.58, 0.40, 0.26, const Color(0xFFFF5E7A), 0.34);
    _blob(canvas, size, 0.94, 0.68, 0.22, const Color(0xFFE8B558), 0.22);

    // dot grid
    final dot = Paint()
      ..color = const Color(0xFF9FE8FF).withValues(alpha: 0.06);
    const gap = 34.0;
    for (double x = gap; x < size.width; x += gap) {
      for (double y = gap; y < size.height; y += gap) {
        canvas.drawCircle(Offset(x, y), 1, dot);
      }
    }

    // vignette
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          center: Alignment.center,
          radius: 1.1,
          colors: [Colors.transparent, Colors.black.withValues(alpha: 0.20)],
          stops: const [0.55, 1],
        ).createShader(rect),
    );
  }

  void _blob(Canvas canvas, Size size, double cx, double cy,
      double radiusFactor, Color color, double alpha) {
    final center = Offset(size.width * cx, size.height * cy);
    final radius = size.longestSide * radiusFactor;
    final blobRect = Rect.fromCircle(center: center, radius: radius);

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = RadialGradient(
          colors: [
            color.withValues(alpha: alpha),
            color.withValues(alpha: alpha * 0.55),
            color.withValues(alpha: alpha * 0.15),
            color.withValues(alpha: 0),
          ],
          stops: const [0, 0.30, 0.65, 1],
        ).createShader(blobRect),
    );
  }

  @override
  bool shouldRepaint(_AuroraPainter old) => false;
}