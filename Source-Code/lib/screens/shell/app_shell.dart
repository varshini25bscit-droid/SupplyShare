import "package:flutter/material.dart";

import "screens/assessment/assessment_screen.dart";
import "screens/checklist/checklist_screen.dart";
import "screens/guides/guides_screen.dart";
import "screens/history/history_screen.dart";
import "screens/home/home_screen.dart";

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;

  static const _pages = <Widget>[
    HomeScreen(),
    AssessmentScreen(),
    ChecklistScreen(),
    GuidesScreen(),
    HistoryScreen(),
  ];

  void _goTo(int i) {
    if (i == 1) {
      Navigator.of(context).pushNamed("/assessment/wizard");
      return;
    }
    setState(() => _index = i);
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final useRail = width >= 900;
    final content = SafeArea(child: IndexedStack(index: _index, children: _pages));

    final settingsAction = IconButton(
      tooltip: "Settings",
      onPressed: () => Navigator.of(context).pushNamed("/settings"),
      icon: const Icon(Icons.settings_outlined),
    );

    if (useRail) {
      return Scaffold(
        appBar: AppBar(title: const Text("SupplyShare"), actions: [settingsAction]),
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: _index,
              onDestinationSelected: _goTo,
              labelType: NavigationRailLabelType.all,
              destinations: const [
                NavigationRailDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: Text("Home")),
                NavigationRailDestination(icon: Icon(Icons.assignment_outlined), selectedIcon: Icon(Icons.assignment), label: Text("Assess")),
                NavigationRailDestination(icon: Icon(Icons.checklist_outlined), selectedIcon: Icon(Icons.checklist), label: Text("Checklist")),
                NavigationRailDestination(icon: Icon(Icons.menu_book_outlined), selectedIcon: Icon(Icons.menu_book), label: Text("Guides")),
                NavigationRailDestination(icon: Icon(Icons.history), selectedIcon: Icon(Icons.history_toggle_off), label: Text("History")),
              ],
            ),
            const VerticalDivider(width: 1),
            Expanded(child: content),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text("SupplyShare"), actions: [settingsAction]),
      body: content,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _goTo,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: "Home"),
          NavigationDestination(icon: Icon(Icons.assignment_outlined), selectedIcon: Icon(Icons.assignment), label: "Assess"),
          NavigationDestination(icon: Icon(Icons.checklist_outlined), selectedIcon: Icon(Icons.checklist), label: "Checklist"),
          NavigationDestination(icon: Icon(Icons.menu_book_outlined), selectedIcon: Icon(Icons.menu_book), label: "Guides"),
          NavigationDestination(icon: Icon(Icons.history), selectedIcon: Icon(Icons.history_toggle_off), label: "History"),
        ],
      ),
    );
  }
}
