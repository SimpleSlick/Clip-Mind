import 'package:material_ui/material_ui.dart';

import '../themes/app_colors.dart';
import '../widgets/glass/glass_panel.dart';

class Homescreen extends StatelessWidget {
  const Homescreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      child: GlassPanel(
        radius: 28,
        blur: 2,
        dim: 0.12,
        child: ClipRRect(
          borderRadius: BorderRadiusGeometry.circular(28),
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.all(25),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'All Clips',
                  style: Theme.of(context).textTheme.headlineSmall
                ),
                const SizedBox(height: 6),
                Text(
                  'Your Clipboard history',
                  style: TextStyle(
                    color: colors.textSecondary,
                    fontSize: 14
                  )
                ),
                const SizedBox(height: 1200),
                Text(
                  'bottom reached, scroll works',
                  style: TextStyle(
                    color: colors.textSecondary,
                    fontSize: 14
                  )
                )
              ]
            )
          )
        )
      )
    );
  }
}
