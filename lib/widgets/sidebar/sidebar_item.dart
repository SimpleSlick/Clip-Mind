import 'package:material_ui/material_ui.dart';

import '../../themes/app_colors.dart';
import '../glass/liquid_glass.dart';

class SidebarItems extends StatefulWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final bool expanded;
  final VoidCallback onTap;

  const SidebarItems({
    super.key,
    required this.icon,
    required this.label,
    required this.selected,
    required this.expanded,
    required this.onTap,
  });

  @override
  State<SidebarItems> createState() => _SidebarItemState();
}

class _SidebarItemState extends State<SidebarItems> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    final content = Row(
      mainAxisAlignment: widget.expanded
          ? MainAxisAlignment.start
          : MainAxisAlignment.center,
      children: [
        Icon(
          widget.icon,
          size: 20,
          color: widget.selected ? colors.accent : colors.textSecondary,
        ),
        if (widget.expanded) ...[
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              widget.label,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: widget.selected
                    ? colors.textPrimary
                    : colors.textSecondary,
                fontSize: 14,
                fontWeight:
                    widget.selected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ),
        ],
      ],
    );

    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
          child: widget.selected
              ? LiquidGlass(
                  radius: 999,
                  padding: EdgeInsets.symmetric(
                    horizontal: widget.expanded ? 14 : 0,
                    vertical: 10,
                  ),
                  child: content,
                )
              : AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: EdgeInsets.symmetric(
                    horizontal: widget.expanded ? 14 : 0,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: _hover ? colors.surfaceHover : Colors.transparent,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: _hover ? colors.glassBorder : Colors.transparent,
                    ),
                  ),
                  child: content,
                ),
        ),
      ),
    );
  }
}