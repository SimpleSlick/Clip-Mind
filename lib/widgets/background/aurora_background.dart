import 'dart:math' as math;
import 'dart:ui';

import 'package:material_ui/material_ui.dart';

class AuroraBackground extends StatefulWidget {
  const AuroraBackground({super.key});
  @override
  State<AuroraBackground> createState() => _AuroraBackground();
}

class _AuroraBackground extends State<AuroraBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 24),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, _) {
        return CustomPaint(
          painter: _AuroraPainter(_ctrl.value),
          size: Size.infinite,
        );
      },
    );
  }
}

class _AuroraPainter extends CustomPainter {
  final double t;
  _AuroraPainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;

    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0A1628), Color(0xFF03060D), Color(0xFF050B18)],
          stops: [0, 0.55, 1],
        ).createShader(rect),
    );

    final angle = t * 2 * math.pi;

    // blobs: color, centerX, centerY, radius, driftAmount, phase, alpha
    _blob(
      canvas,
      size,
      const Color(0xFF2E7FE8),
      0.18,
      0.12,
      0.55,
      0.06,
      angle,
      0.50,
    );
    _blob(
      canvas,
      size,
      const Color(0xFF6FD3FF),
      0.85,
      0.18,
      0.42,
      0.05,
      angle + 2.1,
      0.34,
    );
    _blob(
      canvas,
      size,
      const Color(0xFF7A5FE0),
      0.72,
      0.85,
      0.50,
      0.07,
      angle + 4.2,
      0.36,
    );
    _blob(
      canvas,
      size,
      const Color(0xFF1F6FD6),
      0.30,
      0.92,
      0.46,
      0.05,
      angle + 1.3,
      0.42,
    );
    _blob(
      canvas,
      size,
      const Color(0xFFE8B558),
      0.55,
      0.55,
      0.30,
      0.04,
      angle + 5.3,
      0.13,
    );

    final dot = Paint()
      ..color = const Color(0xFF9FE8FF).withValues(alpha: 0.05);
    const gap = 34.0;
    for (double x = gap; x < size.width; x += gap) {
      for (double y = gap; y < size.width; y += gap) {
        canvas.drawCircle(Offset(x, y), 1, dot);
      }
    }

    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          center: Alignment.center,
          radius: 1.1,
          colors: [Colors.transparent, Colors.black.withValues(alpha: 0.45)],
          stops: const [0.55, 1],
        ).createShader(rect),
    );
  }

  void _blob(
    Canvas canvas,
    Size size,
    Color color,
    double cx,
    double cy,
    double radiusFactor,
    double drift,
    double phase,
    double alpha,
  ) {
    final center = Offset(
      size.width * (cx + drift * math.cos(phase)),
      size.height * (cy + drift * math.sin(phase)),
    );

    final radius = size.longestSide * radiusFactor;
    final blobRect = Rect.fromCircle(center: center, radius: radius);

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = RadialGradient(
          colors: [
            color.withValues(alpha: alpha),
            color.withValues(alpha: alpha * 0.35),
            color.withValues(alpha: 0),
          ],
          stops: const [0, 0.45, 1],
        ).createShader(blobRect)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 60),
    );
  }

  @override
  bool shouldRepaint(_AuroraPainter old) => old.t != t;
}
