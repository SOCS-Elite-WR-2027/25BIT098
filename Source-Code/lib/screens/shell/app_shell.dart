import 'package:material_ui/material_ui.dartui.dart';

import '../../state/trackiva_controller.dart';
import '../learn/learn_screen.dart';
import '../overview/overview_screen.dart';
import '../summary/summary_screen.dart';
import '../tracker/tracker_screen.dart';

class AppShell extends StatefulWidget {
  final TrackivaController controller;

  const AppShell({super.key, required this.controller});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _selectedIndex = 0;

  void _navigateToTab(int index) {
    setState(() {
      _selectedIndex = index.clamp(0, 3);
    });
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      OverviewScreen(
        controller: widget.controller,
        onNavigateToTab: _navigateToTab,
      ),
      TrackerScreen(controller: widget.controller),
      LearnScreen(
        controller: widget.controller,
        onNavigateToTracker: () => _navigateToTab(1),
      ),
      SummaryScreen(controller: widget.controller),
    ];

    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _navigateToTab,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard_rounded),
            label: 'Overview',
          ),
          NavigationDestination(
            icon: Icon(Icons.checklist_rtl_outlined),
            selectedIcon: Icon(Icons.checklist_rtl_rounded),
            label: 'Tracker',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book_rounded),
            label: 'Learn',
          ),
          NavigationDestination(
            icon: Icon(Icons.analytics_outlined),
            selectedIcon: Icon(Icons.analytics_rounded),
            label: 'Summary',
          ),
        ],
      ),
    );
  }
}
