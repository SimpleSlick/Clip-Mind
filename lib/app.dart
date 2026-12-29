import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'themes/app_colors.dart';
import 'themes/app_theme.dart';
import 'models/app_section.dart';
import 'widgets/sidebar/sidebar.dart';
import 'screens/homeScreen.dart';

class ClipMind extends StatefulWidget {
  const ClipMind({super.key});

  @override
  State<ClipMind> createState() => _ClipMindState();
}

class _ClipMindState extends State<ClipMind> {
  bool _collapsed = false;
  AppSection _active = AppSection.allClips;

  Widget _buildPage() {
    return switch (_active) {
      AppSection.allClips => const Homescreen(),
      _ => Center(
        child: Text(
          '${_active.name} page - Coming Soon',
          style: TextStyle(color: Colors.white38),
        ),
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ClipMind',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.dark,
      home: CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.keyB, control: true): () {
            setState(() => _collapsed = !_collapsed);
          },
        },

        child: Focus(
          autofocus: true,
          child: Builder(
            builder: (context) {
              final colors = AppColors.of(context);
              return Scaffold(
                body: Stack(
                  children: [
                    Positioned.fill(
                      child: IgnorePointer(
                        child: Stack(
                          children: [
                            _glow(colors.accent, 560, left: -160, top: -200),
                            _glow(
                              const Color(0xFF1F6FD6),
                              420,
                              right: -120,
                              top: -160,
                            ),
                            _glow(
                              const Color(0xFF6FD3FF),
                              480,
                              left: 500,
                              bottom: -260,
                            ),
                            _glow(
                              const Color(0xFFE8B558),
                              380,
                              right: 260,
                              bottom: -180,
                            ),
                          ],
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        Sidebar(
                          expanded: !_collapsed,
                          selected: _active,
                          onToggle: () =>
                              setState(() => _collapsed = !_collapsed),
                          onSelect: (section) =>
                              setState(() => _active = section),
                        ),
                        Expanded(child: _buildPage()),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _glow(
    Color color,
    double size, {
    double? left,
    double? right,
    double? top,
    double? bottom,
  }) {
    return Positioned(
      left: left,
      right: right,
      top: top,
      bottom: bottom,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [color.withValues(alpha: 0.22), Colors.transparent],
            stops: const [0, 0.65],
          ),
        ),
      ),
    );
  }
}
