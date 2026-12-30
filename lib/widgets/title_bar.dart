import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:window_manager/window_manager.dart';

import '../themes/app_colors.dart';

enum _Glyph { minimize, maximize, restore, close }

class TitleBar extends StatefulWidget {
  const TitleBar({super.key});

  @override
  State<TitleBar> createState() => _TitleBarState();
}

class _TitleBarState extends State<TitleBar> with WindowListener {
  bool _maximized = false;

  @override
  void initState() {
    super.initState();
    windowManager.addListener(this);
  }

  @override
  void dispose() {
    windowManager.removeListener(this);
    super.dispose();
  }

  @override
  void onWindowMaximize() => setState(() => _maximized = true);

  @override
  void onWindowUnmaximize() => setState(() => _maximized = false);

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return SizedBox(
      height: 40,
      child: Row(
        children: [
          Expanded(
            child: DragToMoveArea(
              child: Padding(
                padding: const EdgeInsets.only(left: 16),
                child: Row(
                  children: [
                    Icon(LucideIcons.zapDir, color: colors.accent, size: 16),
                    const SizedBox(width: 8),
                    Text(
                      'ClipMind',
                      style: TextStyle(
                        color: colors.textSecondary,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          _WindowButton(
            glyph: _Glyph.minimize,
            onTap: () => windowManager.minimize(),
          ),
          _WindowButton(
            glyph: _maximized ? _Glyph.restore : _Glyph.maximize,
            onTap: () async {
              if (await windowManager.isMaximized()) {
                windowManager.unmaximize();
              } else {
                windowManager.maximize();
              }
            },
          ),
          _WindowButton(
            glyph: _Glyph.close,
            isClose: true,
            onTap: () => windowManager.close(),
          ),
          const SizedBox(width: 8),
        ],
      ),
    );
  }
}

class _WindowButton extends StatefulWidget {
  final _Glyph glyph;
  final VoidCallback onTap;
  final bool isClose;

  const _WindowButton({
    required this.glyph,
    required this.onTap,
    this.isClose = false,
  });

  @override
  State<_WindowButton> createState() => _WindowButtonState();
}

class _WindowButtonState extends State<_WindowButton> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final iconColor = _hover && widget.isClose
        ? Colors.white
        : _hover
        ? colors.textPrimary
        : colors.textSecondary;

    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          width: 44,
          height: 32,
          margin: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
          decoration: BoxDecoration(
            color: _hover
                ? (widget.isClose
                      ? const Color(0xFFE81123).withValues(alpha: 0.85)
                      : Colors.white.withValues(alpha: 0.10))
                : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: _hover && !widget.isClose
                  ? Colors.white.withValues(alpha: 0.18)
                  : Colors.transparent,
            ),
          ),
          child: Center(
            child: CustomPaint(
              size: const Size(14, 14),
              painter: _GlyphPainter(widget.glyph, iconColor),
            ),
          ),
        ),
      ),
    );
  }
}

class _GlyphPainter extends CustomPainter {
  final _Glyph glyph;
  final Color color;
  _GlyphPainter(this.glyph, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..strokeWidth = 1.3
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final w = size.width;
    final h = size.height;
    final c = Offset(w / 2, h / 2);

    switch (glyph) {
      case _Glyph.minimize:
        // short line, centered lower
        canvas.drawLine(
          Offset(c.dx - 4, c.dy + 3),
          Offset(c.dx + 4, c.dy + 3),
          p,
        );
      case _Glyph.maximize:
        _corners(canvas, p, 1.5, 4.5);
      case _Glyph.restore:
        _corners(canvas, p, 3.5, 3.5);
      case _Glyph.close:
        // X with center gap: 4 short strokes
        const r = 4.5; // outer reach
        const g = 1.6; // gap from center
        canvas.drawLine(c + const Offset(-r, -r), c + const Offset(-g, -g), p);
        canvas.drawLine(c + const Offset(g, g), c + const Offset(r, r), p);
        canvas.drawLine(c + const Offset(r, -r), c + const Offset(g, -g), p);
        canvas.drawLine(c + const Offset(-g, g), c + const Offset(-r, r), p);
    }
  }

  // 4 corner brackets. inset = distance from edge, len = arm length
  void _corners(Canvas canvas, Paint p, double inset, double len) {
    const s = 14.0;
    final a = inset;
    final b = s - inset;
    // top-left
    canvas.drawLine(Offset(a, a + len), Offset(a, a), p);
    canvas.drawLine(Offset(a, a), Offset(a + len, a), p);
    // top-right
    canvas.drawLine(Offset(b - len, a), Offset(b, a), p);
    canvas.drawLine(Offset(b, a), Offset(b, a + len), p);
    // bottom-right
    canvas.drawLine(Offset(b, b - len), Offset(b, b), p);
    canvas.drawLine(Offset(b, b), Offset(b - len, b), p);
    // bottom-left
    canvas.drawLine(Offset(a + len, b), Offset(a, b), p);
    canvas.drawLine(Offset(a, b), Offset(a, b - len), p);
  }

  @override
  bool shouldRepaint(_GlyphPainter old) =>
      old.glyph != glyph || old.color != color;
}
