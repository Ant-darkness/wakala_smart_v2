import 'package:flutter/material.dart';

class AccountTypeCard extends StatelessWidget {
  const AccountTypeCard({
    required this.title,
    required this.description,
    required this.icon,
    required this.value,
    required this.groupValue,
    required this.onTap,
    this.enabled = true,
    super.key,
  });

  final String title;
  final String description;
  final IconData icon;
  final String value;
  final String? groupValue;
  final ValueChanged<String> onTap;
  final bool enabled;

  bool get _isSelected => value == groupValue;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Semantics(
      button: true,
      selected: _isSelected,
      enabled: enabled,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        decoration: BoxDecoration(
          color: _isSelected
              ? colors.primaryContainer.withValues(alpha: 0.55)
              : colors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: _isSelected ? colors.primary : colors.outlineVariant,
            width: _isSelected ? 1.6 : 0.8,
          ),
          boxShadow: _isSelected
              ? [
                  BoxShadow(
                    color: colors.primary.withValues(alpha: 0.10),
                    blurRadius: 14,
                    offset: const Offset(0, 5),
                  ),
                ]
              : [
                  BoxShadow(
                    color: colors.shadow.withValues(alpha: 0.045),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: enabled ? () => onTap(value) : null,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: _isSelected
                          ? colors.primary.withValues(alpha: 0.12)
                          : colors.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Icon(
                      icon,
                      color: _isSelected
                          ? colors.primary
                          : colors.onSurfaceVariant,
                      size: 25,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          description,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    _isSelected
                        ? Icons.radio_button_checked
                        : Icons.radio_button_off,
                    color: _isSelected
                        ? colors.primary
                        : colors.onSurfaceVariant,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
