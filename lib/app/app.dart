import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme/app_theme.dart';
import '../features/auth/data/auth_repository.dart';
import '../features/history/application/history_controller.dart';
import '../features/history/data/scan_repository.dart';
import '../features/profile/data/user_repository.dart';
import '../features/scan/data/label_capture_service.dart';
import 'auth_gate.dart';
import 'session_controller.dart';

class UnlabelledApp extends StatefulWidget {
  const UnlabelledApp({super.key});

  @override
  State<UnlabelledApp> createState() => _UnlabelledAppState();
}

class _UnlabelledAppState extends State<UnlabelledApp> {
  final _navigatorKey = GlobalKey<NavigatorState>();

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Data sources.
        Provider(create: (_) => AuthRepository()),
        Provider(create: (_) => UserRepository()),
        Provider(create: (_) => ScanRepository()),
        Provider(create: (_) => LabelCaptureService()),
        // App state.
        ChangeNotifierProvider(create: (c) => SessionController(c.read<AuthRepository>(), c.read<UserRepository>())),
        ChangeNotifierProxyProvider<SessionController, HistoryController>(
          create: (c) => HistoryController(c.read<ScanRepository>()),
          update: (_, session, history) => history!..bind(session.uid, session.profile),
        ),
      ],
      child: MaterialApp(
        title: 'Unlabelled',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        navigatorKey: _navigatorKey,
        home: AuthGate(navigatorKey: _navigatorKey),
      ),
    );
  }
}
