import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../explore/explore_screen.dart';
import '../notebook/notebook_screen.dart';
import '../quest/quest_cover.dart';
import '../today/today.dart';
import '../today/today_screen.dart';
import '../ui/theme.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const _tabs = [TodayScreen(), ExploreScreen(), NotebookScreen()];
  static const _destinations = [
    NavigationDestination(
      icon: Icon(Icons.today_outlined),
      selectedIcon: Icon(Icons.today),
      label: 'Today',
    ),
    NavigationDestination(icon: Icon(Icons.search), label: 'Explore'),
    NavigationDestination(
      icon: Icon(Icons.menu_book_outlined),
      selectedIcon: Icon(Icons.menu_book),
      label: 'Notebook',
    ),
  ];
  int _selected = 0;

  void _open(int tab) => setState(() => _selected = tab);

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: _selected == 0,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) _open(0);
    },
    child: Row(
      children: [
        if (context.isWide)
          _SideTabs(
            destinations: _destinations,
            selected: _selected,
            onSelect: _open,
          ),
        Expanded(
          // Keeps the open tab as it is when the phone is turned.
          key: const ValueKey('tab'),
          child: MediaQuery.removePadding(
            context: context,
            removeLeft: context.isWide,
            child: Scaffold(
              body: _tabs[_selected],
              bottomNavigationBar: context.isWide
                  ? null
                  : NavigationBar(
                      selectedIndex: _selected,
                      onDestinationSelected: _open,
                      destinations: _destinations,
                    ),
            ),
          ),
        ),
      ],
    ),
  );
}

/// The tabs beside the page, in the color of the quest that is open.
class _SideTabs extends ConsumerWidget {
  const _SideTabs({
    required this.destinations,
    required this.selected,
    required this.onSelect,
  });

  final List<NavigationDestination> destinations;
  final int selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context, WidgetRef ref) => QuestCover(
    lesson: selected == 0 ? ref.watch(todayLessonProvider).valueOrNull : null,
    child: Builder(
      builder: (context) {
        final bar = AppBarTheme.of(context);
        final ink = bar.foregroundColor!;
        final label = context.text.labelMedium!.copyWith(color: ink);
        return MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.3,
          child: NavigationRail(
            backgroundColor: bar.backgroundColor,
            indicatorColor: ink.withValues(alpha: .16),
            groupAlignment: 0,
            labelType: NavigationRailLabelType.all,
            selectedIconTheme: IconThemeData(color: ink),
            unselectedIconTheme: IconThemeData(color: ink),
            selectedLabelTextStyle: label.copyWith(fontWeight: FontWeight.w700),
            unselectedLabelTextStyle: label,
            selectedIndex: selected,
            onDestinationSelected: onSelect,
            destinations: [
              for (final tab in destinations)
                NavigationRailDestination(
                  icon: tab.icon,
                  selectedIcon: tab.selectedIcon,
                  label: Text(tab.label),
                ),
            ],
          ),
        );
      },
    ),
  );
}
