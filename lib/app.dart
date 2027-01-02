import 'dart:io';

import 'package:launch_at_startup/legacy.dart';
import 'package:material_ui/material_ui.dart' hide Menu, MenuItem;
import 'package:flutter/services.dart';
import 'package:tray_manager/legacy.dart';
import 'package:window_manager/window_manager.dart';

import 'themes/app_theme.dart';
import 'models/app_section.dart';
import 'models/clip_item.dart';
import 'widgets/sidebar/sidebar.dart';
import 'screens/homeScreen.dart';
import 'widgets/title_bar.dart';
import 'widgets/background/aurora_background.dart';
import 'services/clipboard_watcher.dart';

class ClipMind extends StatefulWidget {
  const ClipMind({super.key});

  @override
  State<ClipMind> createState() => _ClipMindState();
}

class _ClipMindState extends State<ClipMind> with WindowListener, TrayListener {
  // Created once. New theme objects on every click can set off a theme
  // animation that rebuilds the whole app while the pill is moving.
  static final _lightTheme = AppTheme.light();
  static final _darkTheme = AppTheme.dark();

  bool _collapsed = false;
  AppSection _active = AppSection.allClips;
  String? _selectedTag;

  // In-memory only for now. DB replaces this later, UI stays same.
  final _clips = <ClipItem>[];
  int _nextId = 0;

  late final _watcher = ClipboardWatcher(
    onCapture: (clip) {
      final now = DateTime.now();
      final text = clip.text;
      setState(() {
        _clips.insert(
          0,
          ClipItem(
            clipId: _nextId++,
            type: text.startsWith('http://') || text.startsWith('https://')
                ? ClipType.link
                : ClipType.text,
            content: text,
            contentHash: text.hashCode.toString(),
            charCount: text.length,
            wordCount: text.trim().split(RegExp(r'\s+')).length,
            sourceApp: clip.sourceApp,
            sourceTitle: clip.sourceTitle,
            createdAt: now,
            updatedAt: now,
            lastCopiedAt: now,
          ),
        );
      });
    },
  );

  @override
  void initState() {
    super.initState();
    _watcher.start();
    windowManager.addListener(this);
    trayManager.addListener(this);
    _initTray();
    _initAutostart();
  }

  @override
  void dispose() {
    _watcher.stop();
    windowManager.removeListener(this);
    trayManager.removeListener(this);
    super.dispose();
  }

  Future<void> _initTray() async {
    final exeDir = File(Platform.resolvedExecutable).parent.path;
    await trayManager.setIcon(
      '$exeDir\\data\\flutter_assets\\assets\\tray.ico',
    );
    await trayManager.setToolTip('ClipMind');
    await trayManager.setContextMenu(
      Menu(
        items: [
          MenuItem(key: 'open', label: 'Open ClipMind'),
          MenuItem.separator(),
          MenuItem(key: 'quit', label: 'Quit'),
        ],
      ),
    );
  }

  Future<void> _initAutostart() async {
    LaunchAtStartup.instance.setup(
      appName: 'ClipMind',
      appPath: Platform.resolvedExecutable,
      args: ['--hidden'],
    );
    await LaunchAtStartup.instance.enable();
  }

  Future<void> _showWindow() async {
    await windowManager.show();
    await windowManager.focus();
  }

  // X button: hide to tray, watcher keeps capturing
  @override
  void onWindowClose() => windowManager.hide();

  // left click tray icon: open
  @override
  void onTrayIconMouseDown() => _showWindow();

  // right click: menu
  @override
  void onTrayIconRightMouseDown() => trayManager.popUpContextMenu();

  @override
  void onTrayMenuItemClick(MenuItem item) async {
    if (item.key == 'open') _showWindow();
    if (item.key == 'quit') {
      await trayManager.destroy();
      await windowManager.setPreventClose(false);
      await windowManager.destroy();
    }
  }

  Widget _buildPages() {
    final isHome = _active == AppSection.allClips;

    return Stack(
      fit: StackFit.expand,
      children: [
        // The home page is hidden, not destroyed, so coming back to it
        // costs no rebuild (and keeps your scroll position)
        Offstage(
          offstage: !isHome,
          child: TickerMode(
            enabled: isHome,
            child: RepaintBoundary(child: Homescreen(clips: _clips)),
          ),
        ),
        if (!isHome)
          Center(
            child: Text(
              '${_active.name} page - Coming Soon',
              style: const TextStyle(color: Colors.white38),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ClipMind',
      debugShowCheckedModeBanner: false,
      theme: _lightTheme,
      darkTheme: _darkTheme,
      themeMode: ThemeMode.dark,
      home: CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.keyB, control: true): () {
            setState(() => _collapsed = !_collapsed);
          },
        },
        child: Focus(
          autofocus: true,
          child: Scaffold(
            body: Stack(
              children: [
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
                              selectedTag: _selectedTag,
                              onToggle: () =>
                                  setState(() => _collapsed = !_collapsed),
                              onSelect: (section) =>
                                  setState(() => _active = section),
                              onSelectTag: (tag) =>
                                  setState(() => _selectedTag = tag),
                            ),
                          ),
                          Expanded(
                            child: _Glide(
                              trigger: _active,
                              child: _buildPages(),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Fades and lifts the page in whenever [trigger] changes.
class _Glide extends StatefulWidget {
  final Object trigger;
  final Widget child;
  const _Glide({required this.trigger, required this.child});

  @override
  State<_Glide> createState() => _GlideState();
}

class _GlideState extends State<_Glide> with SingleTickerProviderStateMixin {
  late final _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 320),
    value: 1,
  );
  late final _curve = CurvedAnimation(
    parent: _ctrl,
    curve: Curves.easeOutCubic,
  );
  late final _slide = Tween(
    begin: const Offset(0, 0.015),
    end: Offset.zero,
  ).animate(_curve);

  @override
  void didUpdateWidget(_Glide old) {
    super.didUpdateWidget(old);
    if (old.trigger != widget.trigger) _ctrl.forward(from: 0);
  }

  @override
  void dispose() {
    _curve.dispose();
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: _curve,
    child: SlideTransition(position: _slide, child: widget.child),
  );
}
