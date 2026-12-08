import 'package:flutter/material.dart';

import '../../domain/entities/security_preferences.dart';

class SecuritySettingsPage extends StatefulWidget {
  const SecuritySettingsPage({
    required this.preferences,
    required this.onSave,
    this.biometricAvailable = false,
    super.key,
  });

  final SecurityPreferences preferences;
  final Future<bool> Function(SecurityPreferences preferences) onSave;
  final bool biometricAvailable;

  @override
  State<SecuritySettingsPage> createState() => _SecuritySettingsPageState();
}

class _SecuritySettingsPageState extends State<SecuritySettingsPage> {
  late SecurityPreferences _preferences;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _preferences = widget.preferences;
  }

  @override
  void didUpdateWidget(covariant SecuritySettingsPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.preferences != widget.preferences) {
      _preferences = widget.preferences;
    }
  }

  void _update(SecurityPreferences updated) {
    setState(() => _preferences = updated);
  }

  Future<void> _save() async {
    if (_isSaving) return;

    setState(() => _isSaving = true);

    try {
      final saved = await widget.onSave(_preferences);
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            saved
                ? 'Mipangilio ya usalama imehifadhiwa.'
                : 'Mipangilio haikuweza kuhifadhiwa.',
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Hitilafu ya kuhifadhi: $error')));
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Mipangilio ya Usalama')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  secondary: const Icon(Icons.fingerprint),
                  title: const Text('Uthibitishaji wa biometriki'),
                  subtitle: Text(
                    widget.biometricAvailable
                        ? 'Tumia alama ya kidole au njia inayoungwa mkono.'
                        : 'Kifaa au huduma ya biometriki haijathibitishwa kuwa inapatikana.',
                  ),
                  value:
                      widget.biometricAvailable &&
                      _preferences.biometricEnabled,
                  onChanged: widget.biometricAvailable
                      ? (value) => _update(
                          _preferences.copyWith(biometricEnabled: value),
                        )
                      : null,
                ),
                const Divider(height: 1),
                SwitchListTile(
                  secondary: const Icon(Icons.verified_user_outlined),
                  title: const Text('Thibitisha kabla ya vitendo nyeti'),
                  subtitle: const Text(
                    'Omba uthibitishaji kabla ya kufanya mabadiliko nyeti.',
                  ),
                  value: _preferences.requireAuthenticationForSensitiveActions,
                  onChanged: (value) => _update(
                    _preferences.copyWith(
                      requireAuthenticationForSensitiveActions: value,
                    ),
                  ),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  secondary: const Icon(Icons.notifications_active_outlined),
                  title: const Text('Arifa za kuingia'),
                  subtitle: const Text(
                    'Pokea taarifa kuhusu shughuli za kuingia kwenye akaunti.',
                  ),
                  value: _preferences.loginAlertsEnabled,
                  onChanged: (value) =>
                      _update(_preferences.copyWith(loginAlertsEnabled: value)),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  secondary: const Icon(Icons.timer_outlined),
                  title: const Text('Muda wa session'),
                  subtitle: const Text(
                    'Tumia muda wa session kuimarisha usalama.',
                  ),
                  value: _preferences.sessionTimeoutEnabled,
                  onChanged: (value) => _update(
                    _preferences.copyWith(sessionTimeoutEnabled: value),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Kufunga akaunti kiotomatiki',
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: DropdownButtonFormField<int>(
                initialValue: _preferences.autoLockMinutes,
                decoration: const InputDecoration(
                  labelText: 'Funga baada ya kutotumika',
                  border: OutlineInputBorder(),
                  suffixText: 'dakika',
                ),
                items: const [1, 5, 10, 15, 30].map((minutes) {
                  return DropdownMenuItem(
                    value: minutes,
                    child: Text('$minutes dakika'),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value == null) return;
                  _update(_preferences.copyWith(autoLockMinutes: value));
                },
              ),
            ),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: _isSaving ? null : _save,
            icon: _isSaving
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.save_outlined),
            label: Text(_isSaving ? 'Inahifadhi...' : 'Hifadhi mabadiliko'),
          ),
        ],
      ),
    );
  }
}
