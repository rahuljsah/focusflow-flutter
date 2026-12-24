import 'package:flutter/material.dart';

import 'screens/habits_screen.dart';
import 'screens/insights_screen.dart';
import 'screens/tasks_screen.dart';
import 'screens/timer_screen.dart';
import 'state/focus_controller.dart';
import 'theme/app_theme.dart';

class FocusFlowApp extends StatelessWidget {
  const FocusFlowApp({super.key, required this.controller});

  final FocusController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        return MaterialApp(
          title: 'FocusFlow',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: controller.themeMode,
          home: FocusHomeShell(controller: controller),
        );
      },
    );
  }
}

class FocusHomeShell extends StatefulWidget {
  const FocusHomeShell({super.key, required this.controller});

  final FocusController controller;

  @override
  State<FocusHomeShell> createState() => _FocusHomeShellState();
}

class _FocusHomeShellState extends State<FocusHomeShell> {
  int _index = 0;

  static const _destinations = [
    NavigationDestination(
      icon: Icon(Icons.timer_outlined),
      selectedIcon: Icon(Icons.timer_rounded),
      label: 'Timer',
    ),
    NavigationDestination(
      icon: Icon(Icons.checklist_outlined),
      selectedIcon: Icon(Icons.checklist_rounded),
      label: 'Tasks',
    ),
    NavigationDestination(
      icon: Icon(Icons.local_fire_department_outlined),
      selectedIcon: Icon(Icons.local_fire_department_rounded),
      label: 'Habits',
    ),
    NavigationDestination(
      icon: Icon(Icons.insights_outlined),
      selectedIcon: Icon(Icons.insights_rounded),
      label: 'Insights',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final pages = [
      TimerScreen(controller: c),
      TasksScreen(controller: c),
      HabitsScreen(controller: c),
      InsightsScreen(controller: c),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 760;
        return Scaffold(
          appBar: AppBar(
            title: const Text(
              'FocusFlow',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            actions: [
              IconButton(
                tooltip: c.settings.darkMode
                    ? 'Switch to light theme'
                    : 'Switch to dark theme',
                onPressed: c.toggleTheme,
                icon: Icon(
                  c.settings.darkMode
                      ? Icons.light_mode_rounded
                      : Icons.dark_mode_rounded,
                ),
              ),
              const SizedBox(width: 8),
            ],
          ),
          body: !c.isLoaded
              ? const Center(child: CircularProgressIndicator())
              : wide
              ? Row(
                  children: [
                    NavigationRail(
                      selectedIndex: _index,
                      onDestinationSelected: (i) => setState(() => _index = i),
                      labelType: NavigationRailLabelType.all,
                      destinations: _destinations
                          .map(
                            (d) => NavigationRailDestination(
                              icon: d.icon,
                              selectedIcon: d.selectedIcon,
                              label: Text(d.label),
                            ),
                          )
                          .toList(),
                    ),
                    const VerticalDivider(width: 1),
                    Expanded(child: pages[_index]),
                  ],
                )
              : pages[_index],
          bottomNavigationBar: wide
              ? null
              : NavigationBar(
                  selectedIndex: _index,
                  onDestinationSelected: (i) => setState(() => _index = i),
                  destinations: _destinations,
                ),
        );
      },
    );
  }
}
