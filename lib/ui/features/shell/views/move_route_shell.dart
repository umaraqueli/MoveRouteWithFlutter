import 'package:flutter/material.dart';

import '../../explore/views/explore_view.dart';

class MoveRouteShell extends StatefulWidget {
  const MoveRouteShell({super.key});

  @override
  State<MoveRouteShell> createState() => _MoveRouteShellState();
}

class _MoveRouteShellState extends State<MoveRouteShell> {
  int _selectedIndex = 0;

  static const _pages = <Widget>[
    ExploreView(),
    _PlaceholderView(
      icon: Icons.route_outlined,
      title: 'Minhas rotas',
      description: 'Suas rotas salvas aparecerão aqui.',
    ),
    _PlaceholderView(
      icon: Icons.timer_outlined,
      title: 'Atividades',
      description: 'Suas atividades gravadas aparecerão aqui.',
    ),
    _PlaceholderView(
      icon: Icons.person_outline,
      title: 'Perfil',
      description: 'Preferências e privacidade.',
    ),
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
            icon: Icon(Icons.route_outlined),
            selectedIcon: Icon(Icons.route),
            label: 'Minhas rotas',
          ),
          NavigationDestination(
            icon: Icon(Icons.timer_outlined),
            selectedIcon: Icon(Icons.timer),
            label: 'Atividades',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Perfil',
          ),
        ],
      ),
    );
  }
}

class _PlaceholderView extends StatelessWidget {
  const _PlaceholderView({
    required this.icon,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 56, color: theme.colorScheme.primary),
            const SizedBox(height: 16),
            Text(title, style: theme.textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text(
              description,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
