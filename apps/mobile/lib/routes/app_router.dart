import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../providers/session_provider.dart';
import '../view/home_shell.dart';
import '../view/workbench_screen.dart';
import '../view/debug_console_screen.dart';

class AppRouter {
  static GoRouter create(SessionProvider session) {
    return GoRouter(
      initialLocation: '/workbench',
      routes: [
        ShellRoute(
          builder: (context, state, child) => HomeShell(child: child),
          routes: [
            GoRoute(
              path: '/workbench',
              builder: (context, state) => const WorkbenchScreen(),
            ),
            GoRoute(
              path: '/debug',
              builder: (context, state) => const DebugConsoleScreen(),
            ),
          ],
        ),
      ],
    );
  }
}
