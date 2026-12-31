import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:window_manager/window_manager.dart';

import '../themes/app_colors.dart';

enum _Glyph { minimize, pin, pinFilled, close }

class TitleBar extends StatefulWidget {
  const TitleBar({super.key});

  @override
  State<TitleBar> createState() => _TitleBarState();
}

class _TitleBarState extends State<TitleBar> {
  bool _pinned = false;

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
            glyph: _pinned ? _Glyph.pinFilled : _Glyph.pin,
            active: _pinned,
            onTap: () async {
              _pinned = !_pinned;
              await windowManager.setAlwaysOnTop(_pinned);
              setState(() {});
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
  final bool active;

  const _WindowButton({
    required this.glyph,
    required this.onTap,
    this.isClose = false,
    this.active = false,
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
        : _hover || widget.active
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
                : widget.active
                ? Colors.white.withValues(alpha: 0.08)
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
    final c = Offset(size.width / 2, size.height / 2);

    switch (glyph) {
      case _Glyph.minimize:
        canvas.drawLine(
          Offset(c.dx - 4, c.dy + 3),
          Offset(c.dx + 4, c.dy + 3),
          p,
        );
      case _Glyph.pin:
      // hollow head + stem
        canvas.drawCircle(Offset(c.dx, c.dy - 2.5), 3, p);
        canvas.drawLine(
          Offset(c.dx, c.dy + 0.5),
          Offset(c.dx, c.dy + 5.5),
          p,
        );
      case _Glyph.pinFilled:
      // solid head + stem = pinned
        canvas.drawCircle(
          Offset(c.dx, c.dy - 2.5),
          3,
          Paint()..color = color,
        );
        canvas.drawLine(
          Offset(c.dx, c.dy + 0.5),
          Offset(c.dx, c.dy + 5.5),
          p,
        );
      case _Glyph.close:
        const r = 4.5;
        const g = 1.6;
        canvas.drawLine(c + const Offset(-r, -r), c + const Offset(-g, -g), p);
        canvas.drawLine(c + const Offset(g, g), c + const Offset(r, r), p);
        canvas.drawLine(c + const Offset(r, -r), c + const Offset(g, -g), p);
        canvas.drawLine(c + const Offset(-g, g), c + const Offset(-r, r), p);
    }
  }

  @override
  bool shouldRepaint(_GlyphPainter old) =>
      old.glyph != glyph || old.color != color;
}