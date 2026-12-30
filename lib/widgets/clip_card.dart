import 'package:material_ui/material_ui.dart';

import '../models/clip_item.dart';
import '../themes/app_colors.dart';
import 'glass/glass_panel.dart';

class ClipCard extends StatelessWidget {
  final ClipItem clip;
  const ClipCard({super.key, required this.clip});

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return RepaintBoundary(
      child: GlassPanel(
        radius: 20,
        blur: 2,
        dim: 0.14,
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              clip.type.name.toUpperCase(),
              style: TextStyle(
                color: colors.accent,
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.2,
              ),
            ),

            const SizedBox(height: 8),
            Expanded(
              child: Text(
                clip.content,
                overflow: TextOverflow.ellipsis,
                maxLines: 12,
                style: TextStyle(
                  color: colors.textPrimary,
                  fontSize: 13.5,
                  height: 1.45,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
