import 'package:flutter/material.dart';

import '../widgets/app_drawer.dart';
import '../widgets/app_top_bar.dart';
import '../widgets/account_switcher.dart';
import '../widgets/drawer_menu_item.dart';

class AppShellPage extends StatelessWidget {
  const AppShellPage({
    required this.child,
    required this.drawerItems,
    required this.selectedItemId,
    required this.onItemSelected,
    this.title = 'WAKALA SMART',
    this.subtitle,
    this.bottomDestinations = const [],
    this.selectedDestinationIndex = 0,
    this.onDestinationSelected,
    this.drawerAccountSwitcher,
    this.userName,
    this.userSubtitle,
    this.actions = const [],
    this.onLogout,
    super.key,
  });

  final Widget child;
  final List<DrawerMenuEntry> drawerItems;
  final String? selectedItemId;
  final ValueChanged<DrawerMenuEntry> onItemSelected;
  final String title;
  final String? subtitle;
  final List<NavigationDestination> bottomDestinations;
  final int selectedDestinationIndex;
  final ValueChanged<int>? onDestinationSelected;
  final AccountSwitcher? drawerAccountSwitcher;
  final String? userName;
  final String? userSubtitle;
  final List<Widget> actions;
  final VoidCallback? onLogout;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final hasBottomNavigation =
        bottomDestinations.isNotEmpty && onDestinationSelected != null;

    final safeIndex = bottomDestinations.isEmpty
        ? 0
        : selectedDestinationIndex.clamp(0, bottomDestinations.length - 1);

    return Scaffold(
      backgroundColor: colors.surface,
      appBar: AppTopBar(
        title: title,
        subtitle: subtitle,
        showMenuButton: true,
        onMenuPressed: () => Scaffold.of(context).openDrawer(),
        actions: actions,
      ),
      drawer: AppDrawer(
        items: drawerItems,
        selectedItemId: selectedItemId,
        onItemSelected: onItemSelected,
        accountSwitcher: drawerAccountSwitcher,
        userName: userName,
        userSubtitle: userSubtitle,
        onLogout: onLogout,
      ),
      body: SafeArea(top: false, child: child),
      bottomNavigationBar: hasBottomNavigation
          ? NavigationBar(
              selectedIndex: safeIndex,
              onDestinationSelected: onDestinationSelected,
              destinations: bottomDestinations,
              backgroundColor: colors.surface,
              elevation: 2,
              indicatorColor: colors.primary.withValues(alpha: 0.12),
              labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
            )
          : null,
    );
  }
}
