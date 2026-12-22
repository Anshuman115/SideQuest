import 'package:flutter/material.dart';

import '../ui/palette.dart';
import 'home_screen.dart';

class SideQuestApp extends StatelessWidget {
  const SideQuestApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'SideQuest',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: Palette.lime,
        brightness: Brightness.dark,
        surface: Palette.surface,
      ),
      scaffoldBackgroundColor: Palette.background,
      fontFamily: 'Arial',
      textTheme: const TextTheme(
        displaySmall: TextStyle(
          fontWeight: FontWeight.w800,
          letterSpacing: -1.3,
        ),
        headlineMedium: TextStyle(
          fontWeight: FontWeight.w800,
          letterSpacing: -1,
        ),
        titleLarge: TextStyle(fontWeight: FontWeight.w800),
        bodyLarge: TextStyle(height: 1.45),
      ),
    ),
    home: const HomeScreen(),
  );
}
