import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_theme.dart';
import '../core/widgets/app_scaffold.dart';
import '../core/widgets/buttons.dart';
import '../core/widgets/plate.dart';
import '../features/auth/presentation/screens/splash_screen.dart';
import '../features/auth/presentation/screens/welcome_screen.dart';
import '../features/home/presentation/screens/home_shell.dart';
import '../features/onboarding/presentation/screens/onboarding_screen.dart';
import 'session_controller.dart';

/// Root route. Chooses the screen from the session state:
///
///   initializing / loading → Splash
///   signed out             → Welcome → Sign up / Sign in
///   signed in, new         → Onboarding (about you → avoid list)
///   signed in, onboarded   → Home
///
/// When the stage changes (sign in, finish onboarding, sign out) any routes
/// pushed on top – e.g. the sign-in form – are popped so the new root shows.
class AuthGate extends StatefulWidget {
  const AuthGate({super.key, required this.navigatorKey});
  final GlobalKey<NavigatorState> navigatorKey;

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  SessionStatus? _lastStage;

  static SessionStatus _stage(SessionStatus s) => s == SessionStatus.loadingProfile ? SessionStatus.initializing : s;

  @override
  Widget build(BuildContext context) {
    final status = context.watch<SessionController>().status;
    final stage = _stage(status);
    if (_lastStage != null && _lastStage != stage && stage != SessionStatus.initializing) {
      WidgetsBinding.instance.addPostFrameCallback((_) => widget.navigatorKey.currentState?.popUntil((r) => r.isFirst));
    }
    _lastStage = stage;

    final child = switch (stage) {
      SessionStatus.signedOut => const WelcomeScreen(),
      SessionStatus.needsOnboarding => const OnboardingScreen(),
      SessionStatus.ready => const HomeShell(),
      SessionStatus.error => const _SessionErrorScreen(),
      _ => const SplashScreen(),
    };

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 400),
      switchInCurve: Curves.easeOut,
      child: KeyedSubtree(key: ValueKey(stage), child: child),
    );
  }
}

class _SessionErrorScreen extends StatelessWidget {
  const _SessionErrorScreen();

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionController>();
    return AppScaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Plate(emoji: '🫥', size: 120, tint: Color(0xFFF2D7C6)),
              const SizedBox(height: 24),
              Text('Something’s not right', style: AppTheme.display(size: 26, weight: FontWeight.w800)),
              const SizedBox(height: 10),
              Text(
                session.errorMessage ?? '',
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.inkSoft, height: 1.4),
              ),
              const SizedBox(height: 28),
              LeafButton(label: 'Try again', icon: Icons.refresh_rounded, onPressed: session.retry),
              const SizedBox(height: 10),
              LeafButton(label: 'Sign out', outlined: true, onPressed: session.signOut),
            ],
          ),
        ),
      ),
    );
  }
}
