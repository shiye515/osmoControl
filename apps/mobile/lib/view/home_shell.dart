import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class HomeShell extends StatelessWidget {
  final Widget child;
  const HomeShell({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.toString();
    final idx = location.startsWith('/debug') ? 1 : 0;

    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: idx,
        onDestinationSelected: (i) {
          if (i == 0) context.go('/workbench');
          if (i == 1) context.go('/debug');
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.tune), label: '工作台'),
          NavigationDestination(icon: Icon(Icons.terminal), label: '调试台'),
        ],
      ),
    );
  }
}
