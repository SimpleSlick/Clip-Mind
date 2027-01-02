import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'dart:convert';

import '../models/clip_item.dart';
import '../themes/app_colors.dart';
import '../widgets/glass/glass_panel.dart';

class ClipDetailScreen extends StatelessWidget {
  final ClipItem clip;
  final VoidCallback onBack;

  const ClipDetailScreen({super.key, required this.clip, required this.onBack});

  String _fmt(DateTime? d) {
    if (d == null) return '—';
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(d.day)}/${two(d.month)}/${d.year}  ${two(d.hour)}:${two(d.minute)}';
  }

  int get _charCount => clip.content.length;

  int get _wordCount {
    final t = clip.content.trim();
    if (t.isEmpty) return 0;
    return t.split(RegExp(r'\s+')).length;
  }

  int get _byteCount => utf8.encode(clip.content).length;

  String get _storage {
    const units = ['B', 'KB', 'MB', 'GB', 'TB'];
    double size = _byteCount.toDouble();
    int u = 0;
    while (size >= 1024 && u < units.length - 1) {
      size /= 1024;
      u++;
    }

    if (u == 0) return '${size.toInt()} B';
    final text = size >= 100
        ? size.toStringAsFixed(0)
        : size.toStringAsFixed(1);
    return '$text ${units[u]}';
  }

  String get _sourceLabel {
    final app = clip.sourceApp;
    final title = clip.sourceTitle;

    if (app == null || app.isEmpty) return '';

    const browsers = {
      'Chrome',
      'Google Chrome',
      'Edge',
      'Microsoft Edge',
      'FireFox',
      'Mozilla Firefox',
      'Brave',
      'Opera',
      'Arc',
    };

    if (!browsers.contains(app)) return 'Windows • $app';
    var page = title ?? '';
    for (final suffix in [
      ' - Google Chrome',
      ' - Microsoft Edge',
      ' — Mozilla FireFox',
      ' - Brave',
      ' - Opera',
    ]) {
      if (page.endsWith(suffix)) {
        page = page.substring(0, page.length - suffix.length);
        break;
      }
    }

    final parts = page.split(' - ');
    final site = parts.length > 1 ? parts.last.trim() : page.trim();

    return site.isEmpty ? 'Browser: $app' : 'Browser: $app . $site';
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final secondary = TextStyle(color: colors.textSecondary, fontSize: 12);
    final source = _sourceLabel;

    return Padding(
      padding: const EdgeInsets.all(12),
      child: Stack(
        children: [
          const Positioned.fill(
            child: GlassPanel(radius: 28, child: SizedBox.expand()),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(28, 24, 28, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // header
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    IconButton(
                      onPressed: onBack,
                      icon: const Icon(LucideIcons.arrowLeft, size: 20),
                    ),
                    const SizedBox(width: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          clip.type.name.toUpperCase(),
                          style: TextStyle(
                            color: colors.accent,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.2,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '$_charCount characters  •  $_wordCount words   •  $_storage',
                          style: secondary,
                        ),
                      ],
                    ),
                    const Spacer(),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          'Created  ${_fmt(clip.createdAt)}',
                          style: secondary,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Last copied  ${_fmt(clip.lastCopiedAt)}',
                          style: secondary,
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // tags row, dummy for now
                Row(
                  children: [
                    if (source.isNotEmpty)
                      Text(
                        source,
                        style: TextStyle(
                          color: colors.textSecondary,
                          fontSize: 13.5,
                        ),
                      ),
                    const Spacer(),
                    _chip(context, 'tag 1'),
                    const SizedBox(width: 8),
                    _chip(context, 'tag 2'),
                    const SizedBox(width: 8),
                    _chip(context, 'more...'),
                  ],
                ),
                const SizedBox(height: 16),

                // content
                Expanded(
                  child: SingleChildScrollView(
                    child: SizedBox(
                      width: double.infinity,
                      child: Padding(
                        padding: const EdgeInsets.only(right: 16),
                        child: SelectableText(
                          clip.content,
                          style: const TextStyle(fontSize: 15, height: 1.6),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // footer
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Updated  ${_fmt(clip.updatedAt)}',
                          style: secondary,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Expires  ${_fmt(clip.expiredAt)}',
                          style: secondary,
                        ),
                      ],
                    ),
                    const Spacer(),
                    if (clip.collectionId != null)
                      Text('In collection', style: secondary),
                    const SizedBox(width: 16),
                    _menuButton(context),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _chip(BuildContext context, String label) {
    final colors = AppColors.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.textSecondary.withValues(alpha: 0.35)),
      ),
      child: Text(label, style: const TextStyle(fontSize: 12)),
    );
  }

  Widget _menuButton(BuildContext context) {
    final colors = AppColors.of(context);
    final controller = MenuController();

    void pick(String v) {
      controller.close();
      // actions wired later
      debugPrint('menu: $v');
    }

    Widget item(String value, String label, IconData icon) {
      return InkWell(
        onTap: () => pick(value),
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
          child: Row(
            children: [
              Icon(icon, size: 16, color: colors.textSecondary),
              const SizedBox(width: 12),
              Text(label, style: const TextStyle(fontSize: 14)),
            ],
          ),
        ),
      );
    }

    return MenuAnchor(
      controller: controller,
      alignmentOffset: const Offset(-146, -480),
      style: MenuStyle(
        backgroundColor: WidgetStatePropertyAll(Colors.transparent),
        shadowColor: WidgetStatePropertyAll(Colors.transparent),
        elevation: WidgetStatePropertyAll(0),
        padding: WidgetStatePropertyAll(EdgeInsets.zero),
      ),

      menuChildren: [
        SizedBox(
          width: 190,
          child: GlassPanel(
            radius: 18,
            backdrop: false,
            blur: 5,
            dim: 0.15,
            padding: const EdgeInsets.all(6),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                item('edit', 'Edit', LucideIcons.pencil),
                item('pin', 'Pin', LucideIcons.pin),
                item('favorite', 'Favorite', LucideIcons.star),
                item('lock', 'Lock', LucideIcons.lock),
                item('sensitive', 'Mark Sensitive', LucideIcons.eyeOff),
                item('archive', 'Archive', LucideIcons.archive),
                item('export', 'Export', LucideIcons.fileDown),
                item('copy', 'Copy', LucideIcons.copy),
                item('paste', 'Paste', LucideIcons.clipboardPaste),
                item('delete', 'Delete', LucideIcons.trash2),
              ],
            ),
          ),
        ),
      ],

      builder: (context, ctrl, child) {
        return GestureDetector(
          onTap: () => ctrl.isOpen ? ctrl.close() : ctrl.open(),
          child: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: colors.textSecondary.withValues(alpha: 0.35),
              ),
            ),
            child: const Icon(LucideIcons.ellipsisVertical, size: 20),
          ),
        );
      },
    );
  }
}
