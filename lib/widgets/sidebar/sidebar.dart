import 'dart:ui';

import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../themes/app_colors.dart';
import '../../models/app_section.dart';
import '../glass/liquid_glass.dart';
import 'sidebar_item.dart';

class Sidebar extends StatefulWidget {
  final bool expanded;
  final VoidCallback onToggle;
  final AppSection selected;
  final ValueChanged<AppSection> onSelect;

  const Sidebar({
    super.key,
    required this.expanded,
    required this.onToggle,
    required this.selected,
    required this.onSelect,
  });

  @override
  State<Sidebar> createState() => _SidebarState();
}

class _SidebarState extends State<Sidebar> with SingleTickerProviderStateMixin {
  static const _items = [
    (LucideIcons.clipboard, 'All Clips', AppSection.allClips),
    (LucideIcons.pin, 'Pinned', AppSection.pinned),
    (LucideIcons.stars, 'Favorites', AppSection.favorites),
    (LucideIcons.code2, 'Snippets', AppSection.snippets),
    (LucideIcons.archive, 'Archive', AppSection.archived),
    (LucideIcons.trash2, 'Bin', AppSection.bin),
  ];

  static const _collections = ['Work', 'Passwords', 'Ideas'];

  // every item: height 40 + vertical margin 2+2 = 44
  static const double _itemH = 44;

  late final AnimationController _ctrl;
  int _from = 0;
  int _to = 0;

  int get _selectedIndex => _items.indexWhere((e) => e.$3 == widget.selected);

  @override
  void initState() {
    super.initState();
    _from = _to = _selectedIndex < 0 ? 0 : _selectedIndex;
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 480),
    )..value = 1;
  }

  @override
  void didUpdateWidget(Sidebar old) {
    super.didUpdateWidget(old);
    final idx = _selectedIndex;
    if (idx >= 0 && idx != _to) {
      _from = _to;
      _to = idx;
      _ctrl.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final expanded = widget.expanded;
    final width = expanded ? 260.0 : 72.0;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 410),
      curve: Curves.easeInOutCubic,
      width: width,
      child: ClipRect(
        child: OverflowBox(
          alignment: Alignment.topLeft,
          minWidth: width,
          maxWidth: width,
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
            child: Container(
              width: width,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    colors.sidebar.withValues(alpha: 0.55),
                    colors.sidebar.withValues(alpha: 0.35),
                  ],
                ),
                border: Border(right: BorderSide(color: colors.glassBorder)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: SizedBox(
                      height: 40,
                      child: Stack(
                        children: [
                          if (expanded)
                            Positioned(
                              left: 2,
                              top: 8,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    LucideIcons.zapDir,
                                    color: colors.accent,
                                    size: 24,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    'ClipMind',
                                    style: TextStyle(
                                      color: colors.textPrimary,
                                      fontSize: 17,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          Positioned(
                            right: expanded ? 0 : 4,
                            top: 0,
                            child: IconButton(
                              onPressed: widget.onToggle,
                              icon: Icon(
                                expanded
                                    ? LucideIcons.panelLeftClose
                                    : LucideIcons.panelLeftOpen,
                                color: colors.textSecondary,
                                size: 20,
                              ),
                              tooltip: expanded ? 'Collapse' : 'Expand',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // items + ONE moving glass pill behind them
                  Stack(
                    children: [
                      if (_selectedIndex >= 0)
                        AnimatedBuilder(
                          animation: _ctrl,
                          builder: (context, _) {
                            final t = Curves.easeInOutCubic.transform(
                              _ctrl.value,
                            );
                            final startTop = _from * _itemH + 2;
                            final endTop = _to * _itemH + 2;
                            final top = startTop + (endTop - startTop) * t;

                            // stretch: 0 at start/end, max mid-flight
                            // sin(pi * t) gives exactly that curve
                            final stretch =
                                (endTop - startTop).abs() *
                                0.55 *
                                (1 - (2 * t - 1).abs());
                            final height = 40 + stretch;
                            final adjustedTop = endTop > startTop
                                ? top
                                : top - stretch;

                            return Positioned(
                              left: 10,
                              right: 10,
                              top: adjustedTop,
                              height: height,
                              child: const LiquidGlass(
                                radius: 999,
                                child: SizedBox.expand(),
                              ),
                            );
                          },
                        ),
                      Column(
                        children: [
                          for (final item in _items)
                            SidebarItems(
                              icon: item.$1,
                              label: item.$2,
                              selected: widget.selected == item.$3,
                              expanded: expanded,
                              onTap: () => widget.onSelect(item.$3),
                            ),
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),
                  if (expanded) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 22),
                      child: Text(
                        'COLLECTIONS',
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                    ),
                    const SizedBox(height: 8),
                    for (int i = 0; i < _collections.length; i++)
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 22,
                          vertical: 6,
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: AppColors.Palette[i],
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.Palette[i].withValues(
                                      alpha: 0.6,
                                    ),
                                    blurRadius: 8,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              _collections[i],
                              style: TextStyle(
                                color: colors.textSecondary,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                  const Spacer(),
                  SidebarItems(
                    icon: LucideIcons.settings2,
                    label: 'Settings',
                    selected: widget.selected == AppSection.settings,
                    expanded: expanded,
                    onTap: () => widget.onSelect(AppSection.settings),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
