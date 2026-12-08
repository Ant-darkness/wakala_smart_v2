import 'package:flutter/material.dart';

import '../../domain/entities/transaction.dart';
import '../widgets/transaction_tile.dart';

class ReturnedTransactionsPage extends StatelessWidget {
  const ReturnedTransactionsPage({
    required this.transactions,
    this.isLoading = false,
    this.errorMessage,
    this.onRefresh,
    this.onTransactionTap,
    super.key,
  });

  /// Orodha hii inatolewa na repository/service yenye mamlaka.
  /// Page hii haibuni vigezo vya kutambua returned transactions.
  final List<Transaction> transactions;

  final bool isLoading;
  final String? errorMessage;
  final Future<void> Function()? onRefresh;
  final ValueChanged<Transaction>? onTransactionTap;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Returned Transactions')),
      body: _buildBody(context),
    );
  }

  Widget _buildBody(BuildContext context) {
    if (isLoading && transactions.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (errorMessage != null && transactions.isEmpty) {
      return _EmptyState(icon: Icons.error_outline, message: errorMessage!);
    }

    if (transactions.isEmpty) {
      return const _EmptyState(
        icon: Icons.assignment_return_outlined,
        message: 'Hakuna returned transactions zilizopatikana.',
      );
    }

    final list = ListView.separated(
      padding: const EdgeInsets.all(12),
      itemCount: transactions.length,
      separatorBuilder: (_, _) => const SizedBox(height: 4),
      itemBuilder: (context, index) {
        final transaction = transactions[index];

        return TransactionTile(
          transaction: transaction,
          onTap: onTransactionTap == null
              ? null
              : () => onTransactionTap!(transaction),
        );
      },
    );

    if (onRefresh == null) {
      return list;
    }

    return RefreshIndicator(onRefresh: onRefresh!, child: list);
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.icon, required this.message});

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: Theme.of(context).colorScheme.outline),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
