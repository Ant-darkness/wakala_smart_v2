import 'package:flutter/material.dart';

import '../../domain/entities/transaction.dart';
import '../widgets/transaction_tile.dart';

class TransactionsListPage extends StatefulWidget {
  const TransactionsListPage({
    required this.transactions,
    this.isLoading = false,
    this.errorMessage,
    this.onRefresh,
    this.onTransactionTap,
    this.onAddTransaction,
    super.key,
  });

  final List<Transaction> transactions;
  final bool isLoading;
  final String? errorMessage;
  final Future<void> Function()? onRefresh;
  final ValueChanged<Transaction>? onTransactionTap;
  final VoidCallback? onAddTransaction;

  @override
  State<TransactionsListPage> createState() => _TransactionsListPageState();
}

class _TransactionsListPageState extends State<TransactionsListPage> {
  String _searchQuery = '';

  List<Transaction> get _filteredTransactions {
    final query = _searchQuery.trim().toLowerCase();

    if (query.isEmpty) {
      return widget.transactions;
    }

    return widget.transactions.where((transaction) {
      return transaction.category.toLowerCase().contains(query) ||
          (transaction.description?.toLowerCase().contains(query) ?? false) ||
          (transaction.referenceNumber?.toLowerCase().contains(query) ??
              false) ||
          transaction.amount.toLowerCase().contains(query) ||
          transaction.transactionType.toLowerCase().contains(query);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Transactions'),
        actions: [
          if (widget.onAddTransaction != null)
            IconButton(
              onPressed: widget.onAddTransaction,
              tooltip: 'Rekodi transaction',
              icon: const Icon(Icons.add),
            ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
              decoration: InputDecoration(
                hintText: 'Tafuta transaction...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchQuery.isEmpty
                    ? null
                    : IconButton(
                        onPressed: () {
                          setState(() {
                            _searchQuery = '';
                          });
                        },
                        icon: const Icon(Icons.clear),
                      ),
                border: const OutlineInputBorder(),
              ),
            ),
          ),
          Expanded(child: _buildContent()),
        ],
      ),
    );
  }

  Widget _buildContent() {
    if (widget.isLoading && widget.transactions.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (widget.errorMessage != null && widget.transactions.isEmpty) {
      return _MessageState(
        icon: Icons.error_outline,
        message: widget.errorMessage!,
      );
    }

    final transactions = _filteredTransactions;

    if (transactions.isEmpty) {
      return _MessageState(
        icon: Icons.receipt_long_outlined,
        message: _searchQuery.isEmpty
            ? 'Hakuna transactions zilizopo.'
            : 'Hakuna transaction inayolingana na utafutaji.',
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
          onTap: widget.onTransactionTap == null
              ? null
              : () => widget.onTransactionTap!(transaction),
        );
      },
    );

    if (widget.onRefresh == null) {
      return list;
    }

    return RefreshIndicator(onRefresh: widget.onRefresh!, child: list);
  }
}

class _MessageState extends StatelessWidget {
  const _MessageState({required this.icon, required this.message});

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
