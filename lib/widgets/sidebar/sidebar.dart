import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../../themes/app_colors.dart';
import '../../models/app_section.dart';
import 'sidebar_item.dart';

class Sidebar extends StatelessWidget {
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

  static const _items = [
    (Icons.content_paste_rounded, 'All Clips', AppSection.allClips),
    (Icons.push_pin_outlined, 'Pinned', AppSection.pinned),
    (Icons.star_outline_rounded, 'Favorites', AppSection.favorites),
    (Icons.code_rounded, 'Snippets', AppSection.snippets),
    (Icons.archive_outlined, 'Archive', AppSection.archived),
    (Icons.delete_outline_rounded, 'Bin', AppSection.bin),
  ];

  static const _collections = ['Work', 'Passwords', 'Ideas'];

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final width = expanded ? 260.0 : 72.0;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 280),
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
                border: Border(
                  right: BorderSide(color: colors.glassBorder),
                ),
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
                                    Icons.bolt_rounded,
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
                              onPressed: onToggle,
                              icon: Icon(
                                expanded
                                    ? Icons.view_sidebar_outlined
                                    : Icons.view_sidebar_rounded,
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
                      selected: selected == item.$3,
                      expanded: expanded,
                      onTap: () => onSelect(item.$3),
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
                                    color: AppColors.Palette[i]
                                        .withValues(alpha: 0.6),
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
                    icon: Icons.settings_outlined,
                    label: 'Settings',
                    selected: selected == AppSection.settings,
                    expanded: expanded,
                    onTap: () => onSelect(AppSection.settings),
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