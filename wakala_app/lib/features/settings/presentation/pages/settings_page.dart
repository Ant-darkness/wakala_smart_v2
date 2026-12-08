import 'package:flutter/material.dart';

import '../widgets/settings_section.dart';
import '../widgets/settings_menu_tile.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({
    this.onLanguageTap,
    this.onThemeTap,
    this.onNotificationTap,
    this.onSecurityTap,
    this.onDailyClosingTap,
    this.onSmartThresholdTap,
    super.key,
  });

  final VoidCallback? onLanguageTap;
  final VoidCallback? onThemeTap;
  final VoidCallback? onNotificationTap;
  final VoidCallback? onSecurityTap;
  final VoidCallback? onDailyClosingTap;
  final VoidCallback? onSmartThresholdTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Mipangilio')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  colors.primary.withValues(alpha: 0.13),
                  colors.tertiary.withValues(alpha: 0.08),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: colors.outlineVariant.withValues(alpha: 0.5),
              ),
            ),
            child: Row(
              children: [
                Icon(Icons.tune_rounded, size: 34, color: colors.primary),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Mipangilio ya programu',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Dhibiti mwonekano, usalama na matumizi ya programu.',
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
          const SizedBox(height: 22),
          SettingsSection(
            title: 'Uzoefu wa programu',
            children: [
              SettingsMenuTile(
                icon: Icons.language_rounded,
                title: 'Lugha',
                subtitle: 'Chagua lugha ya programu',
                onTap: onLanguageTap,
              ),
              SettingsMenuTile(
                icon: Icons.palette_outlined,
                title: 'Muonekano',
                subtitle: 'Mandhari ya mwanga au giza',
                onTap: onThemeTap,
              ),
              SettingsMenuTile(
                icon: Icons.notifications_none_rounded,
                title: 'Arifa',
                subtitle: 'Dhibiti aina za arifa',
                onTap: onNotificationTap,
              ),
            ],
          ),
          const SizedBox(height: 16),
          SettingsSection(
            title: 'Uendeshaji na usalama',
            children: [
              SettingsMenuTile(
                icon: Icons.security_rounded,
                title: 'Usalama',
                subtitle: 'Biometric na ulinzi wa akaunti',
                onTap: onSecurityTap,
              ),
              SettingsMenuTile(
                icon: Icons.event_available_outlined,
                title: 'Kufunga hesabu za siku',
                subtitle: 'Mipangilio ya daily closing',
                onTap: onDailyClosingTap,
              ),
              SettingsMenuTile(
                icon: Icons.speed_rounded,
                title: 'Smart thresholds',
                subtitle: 'Viwango vya tahadhari',
                onTap: onSmartThresholdTap,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
