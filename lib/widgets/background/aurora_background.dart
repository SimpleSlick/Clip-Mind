import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

class AuroraBackground extends StatefulWidget {
  const AuroraBackground({super.key});
  @override
  State<AuroraBackground> createState() => _AuroraBackgroundState();
}

class _AuroraBackgroundState extends State<AuroraBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 16),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: Stack(
        fit: StackFit.expand,
        children: [
          // static layer: paints once, never again
          const CustomPaint(painter: _StaticPainter()),
          // animated layer: only blobs
          AnimatedBuilder(
            animation: _ctrl,
            builder: (context, _) =>
                CustomPaint(painter: _BlobPainter(_ctrl.value)),
          ),
          // vignette on top, static
          const CustomPaint(painter: _VignettePainter()),
        ],
      ),
    );
  }
}

class _StaticPainter extends CustomPainter {
  const _StaticPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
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

    final dot = Paint()
      ..color = const Color(0xFF9FE8FF).withValues(alpha: 0.06);
    const gap = 34.0;
    for (double x = gap; x < size.width; x += gap) {
      for (double y = gap; y < size.height; y += gap) {
        canvas.drawCircle(Offset(x, y), 1, dot);
      }
    }
  }

  @override
  bool shouldRepaint(_StaticPainter old) => false;
}

class _BlobPainter extends CustomPainter {
  final double t;
  _BlobPainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final angle = t * 2 * math.pi;
    _blob(canvas, size, const Color(0xFF2E7FE8), 0.20, 0.15, 0.36, 0.13, angle, 0.75);
    _blob(canvas, size, const Color(0xFF6FD3FF), 0.82, 0.20, 0.30, 0.12, angle + 2.1, 0.55);
    _blob(canvas, size, const Color(0xFF7A5FE0), 0.74, 0.82, 0.34, 0.14, angle + 4.2, 0.60);
    _blob(canvas, size, const Color(0xFF1F6FD6), 0.28, 0.88, 0.32, 0.11, angle + 1.3, 0.65);
    _blob(canvas, size, const Color(0xFFFF5E7A), 0.60, 0.42, 0.24, 0.10, angle + 5.3, 0.34);
    _blob(canvas, size, const Color(0xFFE8B558), 0.92, 0.70, 0.20, 0.09, angle + 3.4, 0.22);
  }

  void _blob(Canvas canvas, Size size, Color color, double cx, double cy,
      double radiusFactor, double drift, double phase, double alpha) {
    final center = Offset(
      size.width * (cx + drift * math.cos(phase)),
      size.height * (cy + drift * math.sin(phase + 1.3)),
    );
    // pulse: radius breathes ±12%
    final pulse = 1 + 0.12 * math.sin(phase * 2);
    final radius = size.longestSide * radiusFactor * pulse;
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
          // tighter core: bright center holds longer, then falls
          stops: const [0, 0.30, 0.65, 1],
        ).createShader(blobRect),
    );
  }

  @override
  bool shouldRepaint(_BlobPainter old) => old.t != t;
}

class _VignettePainter extends CustomPainter {
  const _VignettePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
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

  @override
  bool shouldRepaint(_VignettePainter old) => false;
}
