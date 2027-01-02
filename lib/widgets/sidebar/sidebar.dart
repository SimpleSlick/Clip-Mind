import 'dart:ui' show lerpDouble;

import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../themes/app_colors.dart';
import '../../models/app_section.dart';
import '../glass/glass_panel.dart';
import '../glass/liquid_glass.dart';
import 'sidebar_item.dart';

class Sidebar extends StatefulWidget {
  final bool expanded;
  final VoidCallback onToggle;
  final AppSection selected;
  final ValueChanged<AppSection> onSelect;
  final List<String> tags;
  final String? selectedTag;
  final ValueChanged<String?> onSelectTag;

  const Sidebar({
    super.key,
    required this.expanded,
    required this.onToggle,
    required this.selected,
    required this.onSelect,
    this.tags = const [
      'flutter',
      'dart',
      'sql',
      'passwords',
      'links',
      'ideas',
      'work',
    ],
    this.selectedTag,
    required this.onSelectTag,
  });

  @override
  State<Sidebar> createState() => _SidebarState();
}

class _SidebarState extends State<Sidebar> with TickerProviderStateMixin {
  static const _items = [
    (LucideIcons.clipboard, 'All Clips', AppSection.allClips),
    (LucideIcons.pin, 'Pinned', AppSection.pinned),
    (LucideIcons.stars, 'Favorites', AppSection.favorites),
    (LucideIcons.code2, 'Snippets', AppSection.snippets),
    (LucideIcons.archive, 'Archive', AppSection.archived),
    (LucideIcons.trash2, 'Bin', AppSection.bin),
  ];

  static const _collections = ['Work', 'Passwords', 'Ideas'];
  static const double _itemH = 44;
  static const double _openW = 248, _closedW = 60;
  // Where the nav items start: 16 gap + 40 header + 20 gap
  static const double _navTop = 76;

  late final AnimationController _pill;
  late final AnimationController _open; // 0 = collapsed, 1 = expanded
  int _from = 0;
  int _to = 0;

  int get _selectedIndex => _items.indexWhere((e) => e.$3 == widget.selected);

  @override
  void initState() {
    super.initState();
    _from = _to = _selectedIndex < 0 ? 0 : _selectedIndex;
    _pill = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 480),
      value: 1,
    );
    _open = AnimationController(vsync: this, value: widget.expanded ? 1 : 0);
  }

  @override
  void didUpdateWidget(Sidebar old) {
    super.didUpdateWidget(old);
    final idx = _selectedIndex;
    if (idx >= 0 && idx != _to) {
      _from = _to;
      _to = idx;
      _pill.forward(from: 0);
    }
    if (old.expanded != widget.expanded) {
      // Starts from wherever it is now, so rapid toggling never jumps
      _open.animateTo(
        widget.expanded ? 1 : 0,
        duration: const Duration(milliseconds: 420),
        curve: Curves.easeInOutCubic,
      );
    }
  }

  @override
  void dispose() {
    _pill.dispose();
    _open.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    // Built here, not on every animation frame
    final wide = RepaintBoundary(child: _content(context, colors, true));
    final narrow = RepaintBoundary(child: _content(context, colors, false));

    return AnimatedBuilder(
      animation: _open,
      builder: (context, _) {
        final t = _open.value;
        final panel = lerpDouble(_closedW, _openW, t)!;

        return Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 0, 12),
          child: SizedBox(
            width: panel,
            child: GlassPanel(
              radius: 24,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _selection(panel),
                  if (t < 1)
                    _layer(
                      'narrow',
                      _closedW,
                      1 - const Interval(0, 0.5).transform(t),
                      !widget.expanded,
                      narrow,
                    ),
                  if (t > 0)
                    _layer(
                      'wide',
                      _openW,
                      const Interval(0.3, 1).transform(t),
                      widget.expanded,
                      wide,
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // Each layout keeps its own fixed width, so nothing squashes mid-animation
  Widget _layer(
    String id,
    double width,
    double opacity,
    bool active,
    Widget child,
  ) {
    return Positioned(
      key: ValueKey(id),
      left: 0,
      top: 0,
      bottom: 0,
      width: width,
      child: IgnorePointer(
        ignoring: !active,
        child: Opacity(opacity: opacity, child: child),
      ),
    );
  }

  Widget _selection(double panel) {
    return AnimatedBuilder(
      key: const ValueKey('pill'),
      animation: _pill,
      builder: (context, _) {
        final t = Curves.easeInOutCubic.transform(_pill.value);
        final start = _from * _itemH + 2;
        final end = _to * _itemH + 2;
        final top = start + (end - start) * t;
        final stretch = (end - start).abs() * 0.55 * (1 - (2 * t - 1).abs());

        return Positioned(
          left: 10,
          width: panel - 20,
          top: _navTop + (end > start ? top : top - stretch),
          height: 40 + stretch,
          child: Visibility(
            visible: _selectedIndex >= 0,
            child: const RepaintBoundary(
              child: LiquidGlass(radius: 999, child: SizedBox.expand()),
            ),
          ),
        );
      },
    );
  }

  Widget _content(BuildContext context, AppColors colors, bool expanded) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 16),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: expanded ? 16 : 12),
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
                  right: 0,
                  top: 2,
                  child: IconButton(
                    onPressed: widget.onToggle,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints.tightFor(
                      width: 36,
                      height: 36,
                    ),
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
        for (final item in _items)
          SidebarItems(
            icon: item.$1,
            label: item.$2,
            selected: widget.selected == item.$3,
            expanded: expanded,
            onTap: () => widget.onSelect(item.$3),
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
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 6),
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
                          color: AppColors.Palette[i].withValues(alpha: 0.6),
                          blurRadius: 8,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    _collections[i],
                    style: TextStyle(color: colors.textSecondary, fontSize: 14),
                  ),
                ],
              ),
            ),

          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22),
            child: Text('TAGS', style: Theme.of(context).textTheme.labelSmall),
          ),

          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (int i = 0; i < widget.tags.length; i++)
                  _tagChip(context, colors, widget.tags[i], i),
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
    );
  }

  Widget _tagChip(BuildContext context, AppColors colors, String tag, int i) {
    final tint = AppColors.Palette[i % AppColors.Palette.length];
    final selected = widget.selectedTag == tag;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () => widget.onSelectTag(selected ? null : tag),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: tint.withValues(alpha: selected ? 0.38 : 0.14),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: tint.withValues(alpha: selected ? 0.85 : 0.35),
            ),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: tint.withValues(alpha: 0.45),
                      blurRadius: 12,
                    ),
                  ]
                : null,
          ),

          child: Text(
            tag,
            style: TextStyle(
              color: selected ? colors.textPrimary : colors.textSecondary,
              fontSize: 12.5,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ),
      ),
    );
  }
}
