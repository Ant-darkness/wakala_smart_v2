import 'package:flutter/material.dart';

class LanguageSettingsPage extends StatelessWidget {
  const LanguageSettingsPage({
    required this.currentLocale,
    required this.onLocaleSelected,
    super.key,
  });

  final Locale currentLocale;
  final ValueChanged<Locale> onLocaleSelected;

  static const List<Locale> supportedLocales = [Locale('sw'), Locale('en')];

  String _languageName(Locale locale) {
    return switch (locale.languageCode) {
      'sw' => 'Kiswahili',
      'en' => 'English',
      _ => locale.languageCode,
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Lugha')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Chagua lugha unayotaka kutumia kwenye programu.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 18),
          for (final locale in supportedLocales)
            Card(
              elevation: 0,
              color: colors.surfaceContainerLow,
              margin: const EdgeInsets.only(bottom: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(
                  color: locale.languageCode == currentLocale.languageCode
                      ? colors.primary
                      : colors.outlineVariant.withValues(alpha: 0.5),
                  width: locale.languageCode == currentLocale.languageCode
                      ? 1.5
                      : 1,
                ),
              ),
              child: RadioListTile<String>(
                value: locale.languageCode,
                // ignore: deprecated_member_use
                groupValue: currentLocale.languageCode,
                // ignore: deprecated_member_use
                onChanged: (value) {
                  if (value != null) {
                    onLocaleSelected(Locale(value));
                  }
                },
                title: Text(
                  _languageName(locale),
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                secondary: Icon(Icons.translate_rounded, color: colors.primary),
                activeColor: colors.primary,
              ),
            ),
        ],
      ),
    );
  }
}
