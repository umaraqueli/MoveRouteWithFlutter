import 'package:flutter/material.dart';

import '../../explore/views/explore_view.dart';
import '../../activities/views/activity_evolution_view.dart';

class MoveRouteShell extends StatefulWidget {
  const MoveRouteShell({super.key});

  @override
  State<MoveRouteShell> createState() => _MoveRouteShellState();
}

class _MoveRouteShellState extends State<MoveRouteShell> {
  int _selectedIndex = 0;

  static const _pages = <Widget>[
    ExploreView(),
    ActivityEvolutionView(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('MoveRoute'),
        backgroundColor: Colors.transparent,
        scrolledUnderElevation: 0,
      ),
      body: SafeArea(child: _pages[_selectedIndex]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() => _selectedIndex = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore),
            label: 'Explorar',
          ),
          NavigationDestination(
            icon: Icon(Icons.timer_outlined),
            selectedIcon: Icon(Icons.timer),
            label: 'Atividades',
          ),
        ],
      ),
    );
  }
}
