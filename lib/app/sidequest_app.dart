import 'package:flutter/material.dart';

import '../features/home/home_screen.dart';

class SideQuestApp extends StatelessWidget {
  const SideQuestApp({super.key});

  @override
  Widget build(BuildContext context) {
    const background = Color(0xFF101311);
    const surface = Color(0xFF191E1A);
    const lime = Color(0xFFC6F66A);
    final scheme = ColorScheme.fromSeed(
      seedColor: lime,
      brightness: Brightness.dark,
      surface: surface,
    );
    return MaterialApp(
      title: 'SideQuest',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: scheme,
        scaffoldBackgroundColor: background,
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
}
