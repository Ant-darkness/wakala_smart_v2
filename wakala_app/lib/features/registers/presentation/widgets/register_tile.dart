import 'package:flutter/material.dart';

import '../../domain/entities/daily_register.dart';

class RegisterTile extends StatelessWidget {
  const RegisterTile({super.key, required this.register, this.onTap});

  final DailyRegister register;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isOpen = register.isOpen;

    return Card(
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: isOpen
              ? theme.colorScheme.primaryContainer
              : theme.colorScheme.surfaceContainerHighest,
          child: Icon(
            isOpen ? Icons.lock_open_outlined : Icons.lock_outline,
            color: isOpen
                ? theme.colorScheme.onPrimaryContainer
                : theme.colorScheme.onSurfaceVariant,
          ),
        ),
        title: Text(
          register.registerDate,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Opening balance: ${register.openingBalance}'),
              if (register.actualBalance != null)
                Text('Actual balance: ${register.actualBalance}'),
              if (register.variance != null)
                Text('Variance: ${register.variance}'),
            ],
          ),
        ),
        trailing: Chip(
          label: Text(register.status),
          visualDensity: VisualDensity.compact,
        ),
      ),
    );
  }
}
