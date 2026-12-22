import 'package:flutter/material.dart';

import '../feed/feed_screen.dart';
import '../history/history_screen.dart';
import '../ideas/ideas_screen.dart';
import '../saved/saved_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const _tabs = [
    (
      screen: FeedScreen(),
      label: 'Discover',
      icon: Icons.explore_outlined,
      selectedIcon: Icons.explore,
    ),
    (
      screen: IdeasScreen(),
      label: 'Ideas',
      icon: Icons.hub_outlined,
      selectedIcon: Icons.hub,
    ),
    (
      screen: HistoryScreen(),
      label: 'History',
      icon: Icons.history_outlined,
      selectedIcon: Icons.history,
    ),
    (
      screen: SavedScreen(),
      label: 'Saved',
      icon: Icons.bookmark_outline,
      selectedIcon: Icons.bookmark,
    ),
  ];
  int selected = 0;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(child: _tabs[selected].screen),
    bottomNavigationBar: NavigationBar(
      selectedIndex: selected,
      onDestinationSelected: (value) => setState(() => selected = value),
      destinations: [
        for (final tab in _tabs)
          NavigationDestination(
            icon: Icon(tab.icon),
            selectedIcon: Icon(tab.selectedIcon),
            label: tab.label,
          ),
      ],
    ),
  );
}
