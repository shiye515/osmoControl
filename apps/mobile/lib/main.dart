import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:logging/logging.dart';

import 'config/app_theme.dart';
import 'providers/session_provider.dart';
import 'providers/ble_provider.dart';
import 'providers/gps_provider.dart';
import 'routes/app_router.dart';

void main() {
  Logger.root.level = Level.ALL;
  Logger.root.onRecord.listen((record) {
    // ignore: avoid_print
    print('[${record.level.name}] ${record.time}: ${record.message}');
  });
  runApp(const OsmoControlApp());
}

class OsmoControlApp extends StatelessWidget {
  const OsmoControlApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => BleProvider()),
        ChangeNotifierProxyProvider<BleProvider, SessionProvider>(
          create: (ctx) => SessionProvider(ctx.read<BleProvider>()),
          update: (ctx, ble, prev) => prev ?? SessionProvider(ble),
        ),
        ChangeNotifierProvider(create: (_) => GpsProvider()),
      ],
      child: Builder(
        builder: (context) {
          final router = AppRouter.create(context.read<SessionProvider>());
          return MaterialApp.router(
            title: '欧思魔控',
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: ThemeMode.system,
            routerConfig: router,
            debugShowCheckedModeBanner: false,
          );
        },
      ),
    );
  }
}
