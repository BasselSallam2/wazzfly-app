import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/offline_banner.dart';

class ClientShell extends StatelessWidget {
  const ClientShell({super.key, required this.child});
  final Widget child;

  static const _tabs = [
    _NavTab(icon: Icons.home_outlined, selectedIcon: Icons.home, label: 'Home', path: '/client/home'),
    _NavTab(
      icon: Icons.work_outline,
      selectedIcon: Icons.work,
      label: 'Projects',
      path: '/client/projects',
    ),
    _NavTab(
      icon: Icons.account_balance_wallet_outlined,
      selectedIcon: Icons.account_balance_wallet,
      label: 'Wallet',
      path: '/client/wallet',
    ),
    _NavTab(
      icon: Icons.chat_bubble_outline,
      selectedIcon: Icons.chat_bubble,
      label: 'Chats',
      path: '/client/chats',
    ),
    _NavTab(
      icon: Icons.person_outline,
      selectedIcon: Icons.person,
      label: 'Profile',
      path: '/client/profile',
    ),
  ];

  int _indexOf(String location) {
    if (location.startsWith('/client/freelancers')) {
      return 1;
    }
    for (var i = 0; i < _tabs.length; i++) {
      if (location.startsWith(_tabs[i].path)) return i;
    }
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.toString();
    final index = _indexOf(location);

    return OfflineBanner(
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: child,
        bottomNavigationBar: NavigationBar(
          selectedIndex: index,
          onDestinationSelected: (i) => context.go(_tabs[i].path),
          destinations: [
            for (final t in _tabs)
              NavigationDestination(
                icon: Icon(t.icon),
                selectedIcon: Icon(t.selectedIcon),
                label: t.label,
              ),
          ],
        ),
      ),
    );
  }
}

class _NavTab {
  const _NavTab({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.path,
  });
  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final String path;
}
