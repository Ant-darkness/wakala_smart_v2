import 'package:flutter/material.dart';

import '../../domain/entities/transaction.dart';

class TransactionTile extends StatelessWidget {
  const TransactionTile({
    required this.transaction,
    this.onTap,
    this.onLongPress,
    super.key,
  });

  final Transaction transaction;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: ListTile(
        onTap: onTap,
        onLongPress: onLongPress,
        leading: CircleAvatar(
          child: Icon(_iconForType(transaction.transactionType)),
        ),
        title: Text(
          transaction.category,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (transaction.description?.isNotEmpty ?? false)
              Text(
                transaction.description!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            Text(
              _formatDate(transaction.transactionAt),
              style: theme.textTheme.bodySmall,
            ),
            Text(
              'Hali: ${transaction.status}',
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '${transaction.currency} ${transaction.amount}',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            if (transaction.referenceNumber != null)
              Text(
                transaction.referenceNumber!,
                style: theme.textTheme.bodySmall,
              ),
          ],
        ),
        isThreeLine: true,
      ),
    );
  }

  IconData _iconForType(String type) {
    switch (type.toUpperCase()) {
      case 'INCOME':
        return Icons.arrow_downward;
      case 'EXPENSE':
        return Icons.arrow_upward;
      case 'TRANSFER':
        return Icons.swap_horiz;
      default:
        return Icons.receipt_long;
    }
  }

  String _formatDate(DateTime date) {
    final local = date.toLocal();

    String twoDigits(int value) => value.toString().padLeft(2, '0');

    return '${twoDigits(local.day)}/'
        '${twoDigits(local.month)}/'
        '${local.year} '
        '${twoDigits(local.hour)}:'
        '${twoDigits(local.minute)}';
  }
}
