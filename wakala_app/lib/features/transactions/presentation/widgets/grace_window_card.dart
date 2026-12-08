import 'package:flutter/material.dart';

class GraceWindowCard extends StatelessWidget {
  const GraceWindowCard({
    required this.isOpen,
    required this.message,
    this.title = 'Dirisha la marekebisho',
    this.onTap,
    super.key,
  });

  /// Hali hii lazima itoke kwenye policy/service yenye mamlaka.
  /// UI haipaswi kuamua muda wa dirisha yenyewe.
  final bool isOpen;

  final String message;
  final String title;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = isOpen ? theme.colorScheme.primary : theme.colorScheme.error;

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                isOpen ? Icons.lock_open : Icons.lock_outline,
                color: color,
                size: 28,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: theme.textTheme.titleMedium),
                    const SizedBox(height: 6),
                    Text(message),
                    const SizedBox(height: 8),
                    Text(
                      isOpen ? 'Dirisha limefunguliwa' : 'Dirisha limefungwa',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: color,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
