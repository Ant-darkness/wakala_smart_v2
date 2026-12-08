import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../domain/entities/expense.dart';

class ExpenseTile extends StatelessWidget {
  const ExpenseTile({
    required this.expense,
    this.onTap,
    this.onDelete,
    super.key,
  });

  final Expense expense;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;

  String _formatDate(DateTime date) {
    return DateFormat('dd MMM yyyy').format(date);
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: const CircleAvatar(child: Icon(Icons.receipt_long)),
        title: Text(
          expense.category,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 5),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (expense.description != null &&
                  expense.description!.isNotEmpty)
                Text(
                  expense.description!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              if (expense.paidTo != null && expense.paidTo!.isNotEmpty)
                Text('Amelipwa: ${expense.paidTo}'),
              const SizedBox(height: 4),
              Text(
                _formatDate(expense.expenseAt),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  expense.amount,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  expense.currency,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
            if (onDelete != null)
              PopupMenuButton<String>(
                tooltip: 'Vitendo',
                onSelected: (value) {
                  if (value == 'delete') {
                    onDelete!();
                  }
                },
                itemBuilder: (context) => const [
                  PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(Icons.delete_outline),
                        SizedBox(width: 8),
                        Text('Futa'),
                      ],
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
