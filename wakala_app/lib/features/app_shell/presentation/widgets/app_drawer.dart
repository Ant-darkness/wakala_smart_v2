import 'package:flutter/material.dart';

import 'account_switcher.dart';
import 'drawer_menu_item.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({
    required this.items,
    required this.selectedItemId,
    required this.onItemSelected,
    this.accountSwitcher,
    this.userName,
    this.userSubtitle,
    this.headerTitle = 'WAKALA SMART',
    this.onLogout,
    super.key,
  });

  final List<DrawerMenuEntry> items;
  final String? selectedItemId;
  final ValueChanged<DrawerMenuEntry> onItemSelected;
  final AccountSwitcher? accountSwitcher;
  final String? userName;
  final String? userSubtitle;
  final String headerTitle;
  final VoidCallback? onLogout;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Drawer(
      backgroundColor: colors.surface,
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 20, 18, 16),
              child: Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [colors.primary, colors.tertiary],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Icon(
                      Icons.account_balance_wallet_rounded,
                      color: colors.onPrimary,
                      size: 25,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      headerTitle,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (userName != null || userSubtitle != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 0, 18, 14),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: colors.surfaceContainerHighest.withValues(
                      alpha: 0.55,
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: colors.primary.withValues(alpha: 0.12),
                        child: Icon(
                          Icons.person_outline_rounded,
                          color: colors.primary,
                        ),
                      ),
                      const SizedBox(width: 11),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (userName != null)
                              Text(
                                userName!,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            if (userSubtitle != null)
                              Text(
                                userSubtitle!,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colors.onSurfaceVariant,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            if (accountSwitcher != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 0, 18, 14),
                child: accountSwitcher!,
              ),
            Divider(
              height: 1,
              color: colors.outlineVariant.withValues(alpha: 0.5),
            ),
            Expanded(
              child: items.isEmpty
                  ? Center(
                      child: Text(
                        'Hakuna menyu kwa sasa',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    )
                  : ListView(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      children: [
                        for (final item in items)
                          DrawerMenuItem(
                            entry: item,
                            selected: item.id == selectedItemId,
                            onTap: () {
                              Navigator.of(context).pop();
                              onItemSelected(item);
                            },
                          ),
                      ],
                    ),
            ),
            if (onLogout != null) ...[
              Divider(
                height: 1,
                color: colors.outlineVariant.withValues(alpha: 0.5),
              ),
              DrawerMenuItem(
                entry: const DrawerMenuEntry(
                  id: 'logout',
                  title: 'Toka kwenye akaunti',
                  icon: Icons.logout_rounded,
                ),
                selected: false,
                onTap: () {
                  Navigator.of(context).pop();
                  onLogout!();
                },
              ),
              const SizedBox(height: 8),
            ],
          ],
        ),
      ),
    );
  }
}
