import 'package:flutter/material.dart';
import '../state/giglog_scope.dart';
import '../theme/app_colors.dart';
import '../widgets/gig_bottom_nav.dart';
import 'concert_archive_screen.dart';
import 'discover_screen.dart';
import 'home_screen.dart';
import 'profile_screen.dart';
import 'wishlist_screen.dart';

/// Persistent navigation shell managing the 5 primary GigLog destinations
/// with floating bottom navigation on phones and NavigationRail on tablets.
class MainShell extends StatefulWidget {
  const MainShell({super.key, this.initialIndex = 0});

  final int initialIndex;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

  void _setTab(int index) {
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final state = GigLogScope.of(context);
    final isWide = MediaQuery.sizeOf(context).width >= 760;

    final pages = [
      HomeScreen(onNavigateTab: _setTab),
      const DiscoverScreen(),
      WishlistScreen(onExploreTap: () => _setTab(1)),
      ConcertArchiveScreen(onExploreTap: () => _setTab(1)),
      ProfileScreen(onNavigateTab: _setTab),
    ];

    if (isWide) {
      return Scaffold(
        backgroundColor: AppColors.background,
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: _currentIndex,
              onDestinationSelected: _setTab,
              backgroundColor: AppColors.surface,
              indicatorColor: AppColors.violetTint,
              labelType: NavigationRailLabelType.all,
              selectedIconTheme:
                  const IconThemeData(color: AppColors.violetMuted),
              unselectedIconTheme:
                  const IconThemeData(color: AppColors.textMuted),
              destinations: gigNavItems
                  .map(
                    (item) => NavigationRailDestination(
                      icon: Icon(item.icon),
                      selectedIcon: Icon(item.activeIcon),
                      label: Text(item.label),
                    ),
                  )
                  .toList(),
            ),
            const VerticalDivider(width: 1, color: AppColors.border),
            Expanded(
              child: IndexedStack(index: _currentIndex, children: pages),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      extendBody: true,
      body: IndexedStack(index: _currentIndex, children: pages),
      bottomNavigationBar: GigBottomNav(
        currentIndex: _currentIndex,
        onTap: _setTab,
        wishlistCount: state.wishlistConcerts.length,
      ),
    );
  }
}
