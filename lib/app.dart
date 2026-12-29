import 'package:flutter/material.dart';
import 'themes/app_theme.dart';
import 'screens/homeScreen.dart';

class ClipMindApp extends StatelessWidget {
  const ClipMindApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ClipMind',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.dark,
      home: const Homescreen(),
    );
  }
}