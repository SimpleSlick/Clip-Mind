import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'themes/app_theme.dart';
import 'models/app_section.dart';
import 'widgets/sidebar/sidebar.dart';
import 'screens/homeScreen.dart';
import 'widgets/title_bar.dart';
import 'widgets/background/aurora_background.dart';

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
              return Scaffold(
                body: Stack(
                  children: [
                    // Boundaries stop one area's repaint redrawing the others
                    const Positioned.fill(
                      child: RepaintBoundary(child: AuroraBackground()),
                    ),
                    Column(
                      children: [
                        const TitleBar(),
                        Expanded(
                          child: Row(
                            children: [
                              RepaintBoundary(
                                child: Sidebar(
                                  expanded: !_collapsed,
                                  selected: _active,
                                  onToggle: () => setState(
                                    () => _collapsed = !_collapsed,
                                  ),
                                  onSelect: (section) =>
                                      setState(() => _active = section),
                                ),
                              ),
                              Expanded(
                                child: RepaintBoundary(child: _buildPage()),
                              ),
                            ],
                          ),
                        ),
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
}