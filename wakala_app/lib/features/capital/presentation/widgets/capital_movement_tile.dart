import 'package:flutter/material.dart';

import '../../domain/entities/capital_movement.dart';

class CapitalMovementTile extends StatelessWidget {
  const CapitalMovementTile({super.key, required this.movement, this.onTap});

  final CapitalMovement movement;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: ListTile(
        onTap: onTap,
        leading: const CircleAvatar(child: Icon(Icons.swap_horiz)),
        title: Text(movement.movementType),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (movement.description != null &&
                movement.description!.isNotEmpty)
              Text(movement.description!),
            Text(
              _formatDate(movement.movementAt),
              style: theme.textTheme.bodySmall,
            ),
            if (movement.referenceNumber != null)
              Text(
                'Reference: ${movement.referenceNumber}',
                style: theme.textTheme.bodySmall,
              ),
          ],
        ),
        trailing: Text(
          '${movement.amount} ${movement.currency}',
          style: theme.textTheme.titleSmall,
        ),
        isThreeLine: true,
      ),
    );
  }

  String _formatDate(DateTime date) {
    final local = date.toLocal();
    final day = local.day.toString().padLeft(2, '0');
    final month = local.month.toString().padLeft(2, '0');
    final year = local.year.toString();

    return '$day/$month/$year';
  }
}
