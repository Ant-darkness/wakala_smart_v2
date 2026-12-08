import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../domain/entities/debtor.dart';

class DebtorTile extends StatelessWidget {
  const DebtorTile({required this.debtor, this.onTap, super.key});

  final Debtor debtor;
  final VoidCallback? onTap;

  String _formatAmount(String amount) {
    return amount;
  }

  String _formatDate(DateTime date) {
    return DateFormat('dd MMM yyyy').format(date);
  }

  Color _statusColor(BuildContext context) {
    if (debtor.isSettled) {
      return Colors.green;
    }

    if (debtor.isOverdue) {
      return Colors.red;
    }

    return Theme.of(context).colorScheme.primary;
  }

  String _statusLabel() {
    if (debtor.isSettled) {
      return 'Imelipwa';
    }

    if (debtor.isOverdue) {
      return 'Imechelewa';
    }

    return 'Haijalipwa';
  }

  @override
  Widget build(BuildContext context) {
    final color = _statusColor(context);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          child: Text(
            debtor.customerName.isNotEmpty
                ? debtor.customerName[0].toUpperCase()
                : '?',
          ),
        ),
        title: Text(
          debtor.customerName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Jumla: ${_formatAmount(debtor.totalAmount)}'),
              const SizedBox(height: 3),
              Text('Amelipa: ${_formatAmount(debtor.paidAmount)}'),
              const SizedBox(height: 3),
              Text(
                'Salio: ${_formatAmount(debtor.balanceAmount)}',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              if (debtor.dueDate != null) ...[
                const SizedBox(height: 3),
                Text('Tarehe ya mwisho: ${_formatDate(debtor.dueDate!)}'),
              ],
              const SizedBox(height: 7),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  _statusLabel(),
                  style: TextStyle(
                    color: color,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
        trailing: onTap == null ? null : const Icon(Icons.chevron_right),
      ),
    );
  }
}
