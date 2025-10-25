import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';


class TabShell extends StatelessWidget {
  final StatefulNavigationShell navigationShell;
  const TabShell({super.key, required this.navigationShell});

  void _onTap(int index) {
    // If tapping current tab, it will pop to that tab's root automatically
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell, // renders the active branch
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: _onTap,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Нүүр',
          ),
          NavigationDestination(
            icon: Icon(Icons.feed_outlined),
            selectedIcon: Icon(Icons.feed),
            label: 'Мэдээлэл',
          ),
          NavigationDestination(
            icon: Icon(Icons.account_box_outlined),
            selectedIcon: Icon(Icons.account_box),
            label: 'Профайл',
          ),
        ],
      ),
    );
  }
}
