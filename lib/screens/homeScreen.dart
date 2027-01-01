import 'dart:math';

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

import '../models/clip_item.dart';
import '../themes/app_colors.dart';
import '../widgets/clip_card.dart';
import '../widgets/glass/glass_panel.dart';
import 'clip_detail_screen.dart';

class _Placed {
  final ClipItem clip;
  int r, c, w, h;
  _Placed(this.clip, this.r, this.c, this.w, this.h);

  // Built once, so resizing doesn't rebuild the card's contents
  late final Widget card = ClipCard(clip: clip);
}

class Homescreen extends StatefulWidget {
  const Homescreen({super.key});

  @override
  State<Homescreen> createState() => _HomescreenState();
}

class _HomescreenState extends State<Homescreen> {
  static final _clips = <ClipItem>[
    for (int i = 0; i < 24; i++)
      ClipItem(
        clipId: i,
        type: i % 5 == 0 ? ClipType.link : ClipType.text,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        contentHash: 'dummy-$i',
        charCount: 0,
        wordCount: 0,
        content: i % 5 == 0
            ? 'https://example.com/some/long/link/$i'
            : 'Clip number $i. ' * (1 + i),
      ),
  ];

  // The packing only changes when the column count does
  int _cols = 0;
  int _rows = 0;
  List<_Placed> _placed = const [];

  ClipItem? _selected; // EDIT 2: null = grid, clip = detail

  final _scroll = _SmoothScrollController();
  final _seen = <int>{}; // cards that have already animated in

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  (int, int) _spanFor(ClipItem clip) {
    final rnd = Random(clip.clipId ?? 0);
    final n = clip.content.length + (clip.type == ClipType.link ? 20 : 0);
    if (n < 40) return (1, 1);
    if (n < 110) return rnd.nextBool() ? (2, 1) : (1, 1);
    if (n < 240) return rnd.nextBool() ? (2, 1) : (1, 2);
    return (2, 2);
  }

  void _pack(int cols) {
    if (cols == _cols) return;
    _cols = cols;
    _seen.clear(); // replay the entrance when the cards rearrange

    final occupied = <String>{};
    final placed = <_Placed>[];

    bool fits(int r, int c, int w, int h) {
      if (c + w > cols) return false;
      for (int dr = 0; dr < h; dr++) {
        for (int dc = 0; dc < w; dc++) {
          if (occupied.contains('${r + dr},${c + dc}')) return false;
        }
      }
      return true;
    }

    void occupy(int r, int c, int w, int h) {
      for (int dr = 0; dr < h; dr++) {
        for (int dc = 0; dc < w; dc++) {
          occupied.add('${r + dr},${c + dc}');
        }
      }
    }

    // place
    for (final clip in _clips) {
      var (w, h) = _spanFor(clip);
      w = w.clamp(1, cols);
      var done = false;
      for (int r = 0; !done; r++) {
        for (int c = 0; c < cols; c++) {
          if (fits(r, c, w, h)) {
            occupy(r, c, w, h);
            placed.add(_Placed(clip, r, c, w, h));
            done = true;
            break;
          }
        }
      }
    }

    // grow pass: stretch into empty cells, within rows already used
    var maxRow = placed.fold(0, (m, p) => max(m, p.r + p.h));
    for (final p in placed) {
      while (fits(p.r, p.c + p.w, 1, p.h)) {
        occupy(p.r, p.c + p.w, 1, p.h);
        p.w++;
      }
      while (p.r + p.h < maxRow && fits(p.r + p.h, p.c, p.w, 1)) {
        occupy(p.r + p.h, p.c, p.w, 1);
        p.h++;
      }
    }

    _rows = placed.fold(0, (m, p) => max(m, p.r + p.h));
    // The lazy grid needs the cards in top-to-bottom order
    placed.sort((a, b) => a.r != b.r ? a.r - b.r : a.c - b.c);
    _placed = placed;
  }

  @override
  Widget build(BuildContext context) {
    // EDIT 3: detail replaces grid
    if (_selected != null) {
      return ClipDetailScreen(
        clip: _selected!,
        onBack: () => setState(() => _selected = null),
      );
    }

    final colors = AppColors.of(context);

    return Padding(
      padding: const EdgeInsets.all(12),
      child: Stack(
        children: [
          const Positioned.fill(
            child: GlassPanel(radius: 28, child: SizedBox.expand()),
          ),
          ClipRRect(
            borderRadius: BorderRadius.circular(28),
            child: LayoutBuilder(
              builder: (context, constraints) {
                const gap = 12.0;
                final width = max(0.0, constraints.maxWidth - 48);
                // Based on the window (with the sidebar open), so cards resize
                // smoothly on collapse instead of reshuffling halfway
                final steady = MediaQuery.sizeOf(context).width - 332;
                final cols = (steady ~/ 150).clamp(4, 8);
                final unit = max(0.0, (width - gap * (cols - 1)) / cols);
                _pack(cols);

                return CustomScrollView(
                  controller: _scroll,
                  physics: const ClampingScrollPhysics(),
                  // Build cards only as they come into view
                  cacheExtent: 0,
                  slivers: [
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
                      sliver: SliverToBoxAdapter(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'All clips',
                              style: Theme.of(context).textTheme.headlineSmall,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Your Clipboard history',
                              style: TextStyle(
                                color: colors.textSecondary,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                      sliver: SliverGrid(
                        gridDelegate: _PackedDelegate(
                          _placed,
                          _rows,
                          unit,
                          gap,
                        ),
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            final p = _placed[index];
                            return _Reveal(
                              key: ValueKey('$cols-${p.clip.clipId}'),
                              animate: _seen.add(p.clip.clipId ?? -1),
                              // EDIT 4: tap opens detail
                              child: GestureDetector(
                                onTap: () =>
                                    setState(() => _selected = p.clip),
                                child: _Hover(child: p.card),
                              ),
                            );
                          },
                          childCount: _placed.length,
                          addAutomaticKeepAlives: false,
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Places the packed cards while letting Flutter skip the off-screen ones.
class _PackedDelegate extends SliverGridDelegate {
  final List<_Placed> tiles;
  final int rows;
  final double unit, gap;
  const _PackedDelegate(this.tiles, this.rows, this.unit, this.gap);

  @override
  SliverGridLayout getLayout(SliverConstraints constraints) =>
      _PackedLayout(tiles, rows, unit, gap);

  @override
  bool shouldRelayout(_PackedDelegate old) =>
      old.tiles != tiles || old.unit != unit;
}

class _PackedLayout extends SliverGridLayout {
  final List<_Placed> tiles;
  final int rows;
  final double unit, gap;
  const _PackedLayout(this.tiles, this.rows, this.unit, this.gap);

  double _top(_Placed p) => p.r * (unit + gap);
  double _height(_Placed p) => p.h * unit + (p.h - 1) * gap;

  @override
  SliverGridGeometry getGeometryForChildIndex(int index) {
    final p = tiles[index];
    return SliverGridGeometry(
      scrollOffset: _top(p),
      crossAxisOffset: p.c * (unit + gap),
      mainAxisExtent: _height(p),
      crossAxisExtent: p.w * unit + (p.w - 1) * gap,
    );
  }

  @override
  int getMinChildIndexForScrollOffset(double scrollOffset) {
    final i = tiles.indexWhere((p) => _top(p) + _height(p) > scrollOffset);
    return i < 0 ? max(0, tiles.length - 1) : i;
  }

  @override
  int getMaxChildIndexForScrollOffset(double scrollOffset) =>
      max(0, tiles.lastIndexWhere((p) => _top(p) <= scrollOffset));

  @override
  double computeMaxScrollOffset(int childCount) =>
      rows == 0 ? 0 : rows * unit + (rows - 1) * gap;
}

/// Fade and rise, played the first time a card appears.
class _Reveal extends StatefulWidget {
  final bool animate;
  final Widget child;
  const _Reveal({super.key, required this.animate, required this.child});

  @override
  State<_Reveal> createState() => _RevealState();
}

class _RevealState extends State<_Reveal> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final CurvedAnimation _curve;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 360),
      value: widget.animate ? 0 : 1,
    )..forward();
    _curve = CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic);
  }

  @override
  void dispose() {
    _curve.dispose();
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: _curve,
    child: SlideTransition(
      position: Tween(
        begin: const Offset(0, 0.08),
        end: Offset.zero,
      ).animate(_curve),
      child: widget.child,
    ),
  );
}

/// Glides on mouse-wheel input instead of jumping a notch at a time.
class _SmoothScrollController extends ScrollController {
  @override
  ScrollPosition createScrollPosition(
    ScrollPhysics physics,
    ScrollContext context,
    ScrollPosition? oldPosition,
  ) => _SmoothPosition(
    physics: physics,
    context: context,
    oldPosition: oldPosition,
  );
}

class _SmoothPosition extends ScrollPositionWithSingleContext {
  _SmoothPosition({
    required super.physics,
    required super.context,
    super.oldPosition,
  });

  double _target = 0;

  @override
  void pointerScroll(double delta) {
    if (delta == 0) return super.pointerScroll(delta);
    // Add to the glide in progress so fast spins don't lose distance
    final from = activity is DrivenScrollActivity ? _target : pixels;
    _target = (from + delta).clamp(minScrollExtent, maxScrollExtent).toDouble();
    if (_target == pixels) return;
    animateTo(
      _target,
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOutCubic,
    );
  }
}

/// A small lift under the mouse. It only scales the already-painted card,
/// so the card isn't redrawn.
class _Hover extends StatefulWidget {
  final Widget child;
  const _Hover({required this.child});

  @override
  State<_Hover> createState() => _HoverState();
}

class _HoverState extends State<_Hover> {
  bool _over = false;

  @override
  Widget build(BuildContext context) => MouseRegion(
    onEnter: (_) => setState(() => _over = true),
    onExit: (_) => setState(() => _over = false),
    child: AnimatedScale(
      scale: _over ? 1.02 : 1,
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOutCubic,
      child: widget.child,
    ),
  );
}