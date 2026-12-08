import 'package:flutter/material.dart';

import '../../domain/entities/operational_line.dart';

class OperationalLineCard extends StatelessWidget {
  const OperationalLineCard({
    required this.line,
    this.onTap,
    this.onToggleActive,
    this.onDelete,
    this.isSaving = false,
    super.key,
  });

  final OperationalLine line;
  final VoidCallback? onTap;
  final ValueChanged<bool>? onToggleActive;
  final VoidCallback? onDelete;
  final bool isSaving;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Column(
          children: [
            ListTile(
              contentPadding: EdgeInsets.zero,
              onTap: onTap,
              leading: CircleAvatar(
                backgroundColor: theme.colorScheme.primaryContainer,
                child: Icon(
                  Icons.category_outlined,
                  color: theme.colorScheme.onPrimaryContainer,
                ),
              ),
              title: Text(
                line.name,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 5),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (line.code != null && line.code!.isNotEmpty)
                      Text('Code: ${line.code}'),
                    Text('Commission rate: ${line.commissionRate}'),
                    if (line.description != null &&
                        line.description!.isNotEmpty)
                      Text(
                        line.description!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                ),
              ),
              trailing: Icon(
                line.isActive ? Icons.check_circle : Icons.pause_circle,
                color: line.isActive ? Colors.green : theme.colorScheme.outline,
              ),
            ),
            const Divider(height: 12),
            Row(
              children: [
                Expanded(
                  child: Text(
                    line.isActive ? 'Active' : 'Inactive',
                    style: theme.textTheme.bodySmall,
                  ),
                ),
                Switch.adaptive(
                  value: line.isActive,
                  onChanged: isSaving ? null : onToggleActive,
                ),
                IconButton(
                  tooltip: 'Delete operational line',
                  onPressed: isSaving ? null : onDelete,
                  icon: const Icon(Icons.delete_outline),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
