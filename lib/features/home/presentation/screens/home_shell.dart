import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/widgets/app_scaffold.dart';
import '../../../explore/presentation/screens/explore_screen.dart';
import '../../../history/application/history_controller.dart';
import '../../../history/presentation/screens/history_screen.dart';
import '../../../history/presentation/screens/saved_screen.dart';
import '../../../profile/presentation/screens/profile_screen.dart';
import '../widgets/app_bottom_nav.dart';
import 'home_screen.dart';

/// Signed-in root: five tabs behind the floating icon bar.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  static const _items = [
    NavItem(Icons.home_outlined, 'Home'),
    NavItem(Icons.restaurant_menu_rounded, 'Learn & swap'),
    NavItem(Icons.receipt_long_outlined, 'History'),
    NavItem(Icons.favorite_border_rounded, 'Saved'),
    NavItem(Icons.account_circle_outlined, 'Profile'),
  ];

  void _select(int i) => setState(() => _index = i);

  @override
  Widget build(BuildContext context) {
    final savedCount = context.select<HistoryController, int>((h) => h.favourites.length);
    return PopScope(
      canPop: _index == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _select(0);
      },
      child: AppScaffold(
        body: IndexedStack(
          index: _index,
          children: [
            HomeScreen(onOpenTab: _select),
            const ExploreScreen(),
            const HistoryScreen(),
            const SavedScreen(),
            const ProfileScreen(),
          ],
        ),
        bottomNavigationBar: AppBottomNav(items: _items, index: _index, onTap: _select, badges: {3: savedCount}),
      ),
    );
  }
}
