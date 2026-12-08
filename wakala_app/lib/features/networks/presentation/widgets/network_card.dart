import 'package:flutter/material.dart';

import '../../domain/entities/mobile_network.dart';

class NetworkCard extends StatelessWidget {
  const NetworkCard({required this.network, this.onTap, super.key});

  final MobileNetwork network;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: theme.colorScheme.primaryContainer,
          child: Icon(
            Icons.network_cell,
            color: theme.colorScheme.onPrimaryContainer,
          ),
        ),
        title: Text(
          network.name,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text('Code: ${network.code}'),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              network.isActive ? Icons.check_circle : Icons.pause_circle,
              color: network.isActive
                  ? Colors.green
                  : theme.colorScheme.outline,
              size: 18,
            ),
            const SizedBox(width: 6),
            Text(
              network.isActive ? 'Active' : 'Inactive',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(width: 4),
            const Icon(Icons.chevron_right),
          ],
        ),
      ),
    );
  }
}
