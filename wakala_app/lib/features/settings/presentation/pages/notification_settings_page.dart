import 'package:flutter/material.dart';

import '../../domain/entities/notification_preferences.dart';

class NotificationSettingsPage extends StatefulWidget {
  const NotificationSettingsPage({
    required this.preferences,
    required this.onSave,
    this.isSaving = false,
    super.key,
  });

  final NotificationPreferences preferences;
  final Future<bool> Function(NotificationPreferences preferences) onSave;
  final bool isSaving;

  @override
  State<NotificationSettingsPage> createState() =>
      _NotificationSettingsPageState();
}

class _NotificationSettingsPageState extends State<NotificationSettingsPage> {
  late NotificationPreferences _preferences;

  @override
  void initState() {
    super.initState();
    _preferences = widget.preferences;
  }

  @override
  void didUpdateWidget(covariant NotificationSettingsPage oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.preferences != widget.preferences) {
      _preferences = widget.preferences;
    }
  }

  void _update(NotificationPreferences value) {
    setState(() => _preferences = value);
  }

  Future<void> _save() async {
    final success = await widget.onSave(_preferences);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Mipangilio ya arifa imehifadhiwa.'
              : 'Imeshindikana kuhifadhi mipangilio.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Arifa')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SwitchListTile(
            value: _preferences.pushEnabled,
            title: const Text('Arifa zote'),
            subtitle: const Text('Washa au zima arifa za programu'),
            onChanged: (value) =>
                _update(_preferences.copyWith(pushEnabled: value)),
          ),
          const Divider(),
          _sectionTitle(context, 'Aina za arifa'),
          SwitchListTile(
            value: _preferences.transactionAlerts,
            title: const Text('Arifa za miamala'),
            onChanged: _preferences.pushEnabled
                ? (value) =>
                      _update(_preferences.copyWith(transactionAlerts: value))
                : null,
          ),
          SwitchListTile(
            value: _preferences.securityAlerts,
            title: const Text('Arifa za usalama'),
            onChanged: _preferences.pushEnabled
                ? (value) =>
                      _update(_preferences.copyWith(securityAlerts: value))
                : null,
          ),
          SwitchListTile(
            value: _preferences.dailyReminders,
            title: const Text('Vikumbusho vya kila siku'),
            onChanged: _preferences.pushEnabled
                ? (value) =>
                      _update(_preferences.copyWith(dailyReminders: value))
                : null,
          ),
          SwitchListTile(
            value: _preferences.syncAlerts,
            title: const Text('Arifa za synchronization'),
            onChanged: _preferences.pushEnabled
                ? (value) => _update(_preferences.copyWith(syncAlerts: value))
                : null,
          ),
          const Divider(),
          _sectionTitle(context, 'Muda wa utulivu'),
          SwitchListTile(
            value: _preferences.quietHoursEnabled,
            title: const Text('Washa muda wa utulivu'),
            subtitle: const Text('Punguza arifa katika muda uliochagua.'),
            onChanged: (value) =>
                _update(_preferences.copyWith(quietHoursEnabled: value)),
          ),
          if (_preferences.quietHoursEnabled) ...[
            ListTile(
              leading: const Icon(Icons.nights_stay_outlined),
              title: const Text('Mwanzo'),
              subtitle: Text(_preferences.quietHoursStart ?? 'Haijawekwa'),
              onTap: () => _pickTime(isStart: true),
            ),
            ListTile(
              leading: const Icon(Icons.wb_sunny_outlined),
              title: const Text('Mwisho'),
              subtitle: Text(_preferences.quietHoursEnd ?? 'Haijawekwa'),
              onTap: () => _pickTime(isStart: false),
            ),
          ],
          const SizedBox(height: 22),
          FilledButton.icon(
            onPressed: widget.isSaving ? null : _save,
            icon: widget.isSaving
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.save_outlined),
            label: const Text('Hifadhi mipangilio'),
          ),
          const SizedBox(height: 12),
          Text(
            'Mabadiliko yataanza kutumika kulingana na huduma za arifa '
            'zilizowezeshwa kwenye kifaa.',
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: colors.onSurfaceVariant),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 6),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleSmall
            ?.copyWith(fontWeight: FontWeight.w800),
      ),
    );
  }

  Future<void> _pickTime({required bool isStart}) async {
    final current = isStart
        ? _preferences.quietHoursStart
        : _preferences.quietHoursEnd;

    final initialTime = _parseTime(current);

    final selected = await showTimePicker(
      context: context,
      initialTime: initialTime,
    );

    if (selected == null || !mounted) return;

    final formatted =
        '${selected.hour.toString().padLeft(2, '0')}:'
        '${selected.minute.toString().padLeft(2, '0')}';

    _update(
      isStart
          ? _preferences.copyWith(quietHoursStart: formatted)
          : _preferences.copyWith(quietHoursEnd: formatted),
    );
  }

  TimeOfDay _parseTime(String? value) {
    if (value == null) return const TimeOfDay(hour: 22, minute: 0);

    final parts = value.split(':');
    if (parts.length != 2) {
      return const TimeOfDay(hour: 22, minute: 0);
    }

    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);

    if (hour == null ||
        minute == null ||
        hour < 0 ||
        hour > 23 ||
        minute < 0 ||
        minute > 59) {
      return const TimeOfDay(hour: 22, minute: 0);
    }

    return TimeOfDay(hour: hour, minute: minute);
  }
}
