import 'package:material_ui/material_ui.dart';
import 'package:window_manager/window_manager.dart';

import 'app.dart';

void main(List<String> args) async {
  WidgetsFlutterBinding.ensureInitialized();
  await windowManager.ensureInitialized();

  const options = WindowOptions(
    size: Size(1280, 800),
    minimumSize: Size(900, 600),
    maximumSize: Size(1400, 900),
    center: true,
    title: "Clipmind",
    titleBarStyle: TitleBarStyle.hidden,
  );

  final startHidden = args.contains('--hidden');

  await windowManager.waitUntilReadyToShow(options, () async {
    await windowManager.setMaximizable(false);
    await windowManager.setPreventClose(true);
    if (!startHidden) {
      await windowManager.show();
      await windowManager.focus();
    }
  });

  runApp(const ClipMind());
}
