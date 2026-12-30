import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../models/clip_item.dart';
import '../themes/app_colors.dart';
import '../widgets/clip_card.dart';
import '../widgets/glass/glass_panel.dart';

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
        id: 'clip-$i',
        type: i % 5 == 0 ? ClipType.link : ClipType.text,
        createdAt: DateTime.now(),
        content: i % 5 == 0
            ? 'https://example.com/some/long/link/$i'
            : 'Clip number $i. ' * (1 + i),
      ),
  ];

  // The packing only changes when the column count does
  int _cols = 0;
  int _rows = 0;
  List<_Placed> _placed = const [];

  (int, int) _spanFor(ClipItem clip) {
    final rnd = Random(clip.id.hashCode);
    final n = clip.content.length + (clip.type == ClipType.link ? 20 : 0);
    if (n < 40) return (1, 1);
    if (n < 110) return rnd.nextBool() ? (2, 1) : (1, 1);
    if (n < 240) return rnd.nextBool() ? (2, 1) : (1, 2);
    return (2, 2);
  }

  void _pack(int cols) {
    if (cols == _cols) return;
    _cols = cols;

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
    _placed = placed;
  }

  @override
  Widget build(BuildContext context) {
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
            child: SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              padding: const EdgeInsets.all(24),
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
                    style: TextStyle(color: colors.textSecondary, fontSize: 14),
                  ),
                  const SizedBox(height: 20),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      const gap = 12.0;
                      final cols = (constraints.maxWidth ~/ 150).clamp(4, 8);
                      final unit =
                          (constraints.maxWidth - gap * (cols - 1)) / cols;
                      _pack(cols);

                      return SizedBox(
                        height: _rows * unit + (_rows - 1) * gap,
                        child: Stack(
                          children: [
                            for (final p in _placed)
                              Positioned(
                                key: ValueKey(p.clip.id),
                                left: p.c * (unit + gap),
                                top: p.r * (unit + gap),
                                width: p.w * unit + (p.w - 1) * gap,
                                height: p.h * unit + (p.h - 1) * gap,
                                child: p.card,
                              ),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}