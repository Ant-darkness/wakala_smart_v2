import 'package:flutter/material.dart';

class ThemeSettingsPage extends StatelessWidget {
  const ThemeSettingsPage({
    required this.currentMode,
    required this.onModeSelected,
    super.key,
  });

  final ThemeMode currentMode;
  final ValueChanged<ThemeMode> onModeSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final options = [
      (
        mode: ThemeMode.system,
        title: 'Fuata kifaa',
        subtitle: 'Tumia mandhari ya simu yako',
        icon: Icons.settings_suggest_outlined,
      ),
      (
        mode: ThemeMode.light,
        title: 'Mwanga',
        subtitle: 'Mandhari yenye mwanga',
        icon: Icons.light_mode_outlined,
      ),
      (
        mode: ThemeMode.dark,
        title: 'Giza',
        subtitle: 'Mandhari yenye giza',
        icon: Icons.dark_mode_outlined,
      ),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Muonekano')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Chagua mandhari ya WAKALA SMART.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 18),
          for (final option in options)
            Card(
              elevation: 0,
              color: colors.surfaceContainerLow,
              margin: const EdgeInsets.only(bottom: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(
                  color: currentMode == option.mode
                      ? colors.primary
                      : colors.outlineVariant.withValues(alpha: 0.5),
                ),
              ),
              child: ListTile(
                onTap: () => onModeSelected(option.mode),
                leading: Icon(option.icon, color: colors.primary, size: 25),
                title: Text(
                  option.title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                subtitle: Text(option.subtitle),
                trailing: Radio<ThemeMode>(
                  value: option.mode,
                  // ignore: deprecated_member_use
                  groupValue: currentMode,
                  // ignore: deprecated_member_use
                  onChanged: (value) {
                    if (value != null) onModeSelected(value);
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }
}
