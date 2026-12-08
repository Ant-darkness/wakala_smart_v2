import 'package:flutter/material.dart';

import '../../application/accounts_controller.dart';
import '../../domain/entities/account_balance.dart';
import '../../domain/entities/financial_account.dart';
import '../widgets/account_balance_card.dart';

class AccountDetailsPage extends StatefulWidget {
  const AccountDetailsPage({
    required this.account,
    required this.controller,
    super.key,
  });

  final FinancialAccount account;
  final AccountsController controller;

  @override
  State<AccountDetailsPage> createState() => _AccountDetailsPageState();
}

class _AccountDetailsPageState extends State<AccountDetailsPage> {
  AccountBalance? _balance;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadBalance();
  }

  Future<void> _loadBalance() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final result = await widget.controller.getAccountBalance(widget.account.id);

    if (!mounted) return;

    setState(() {
      _balance = result;
      _isLoading = false;

      if (result == null) {
        _errorMessage =
            widget.controller.errorMessage ??
            'Taarifa za salio hazikupatikana.';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final account = widget.account;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Taarifa za akaunti'),
        actions: [
          IconButton(
            onPressed: _isLoading ? null : _loadBalance,
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadBalance,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 26,
                          child: Icon(
                            account.accountType.isCash
                                ? Icons.account_balance_wallet_outlined
                                : Icons.account_balance_outlined,
                            size: 28,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                account.name,
                                style: theme.textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(account.accountType.displayName),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 28),
                    _DetailRow(label: 'Account ID', value: account.id),
                    _DetailRow(label: 'Currency', value: account.currency),
                    _DetailRow(
                      label: 'Aina ya akaunti',
                      value: account.accountType.code,
                    ),
                    _DetailRow(
                      label: 'Hali',
                      value: account.isActive ? 'Active' : 'Inactive',
                      valueColor: account.isActive
                          ? Colors.green
                          : theme.colorScheme.error,
                    ),
                    if (account.description != null &&
                        account.description!.trim().isNotEmpty)
                      _DetailRow(label: 'Maelezo', value: account.description!),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (_isLoading)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_errorMessage != null)
              _BalanceError(message: _errorMessage!, onRetry: _loadBalance)
            else if (_balance != null)
              AccountBalanceCard(balance: _balance!),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Taarifa za mfumo',
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 12),
                    _DetailRow(
                      label: 'Imeundwa',
                      value: _formatDate(account.createdAt),
                    ),
                    _DetailRow(
                      label: 'Imesasishwa',
                      value: _formatDate(account.updatedAt),
                    ),
                    if (account.deletedAt != null)
                      _DetailRow(
                        label: 'Imefutwa',
                        value: _formatDate(account.deletedAt!),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime value) {
    final local = value.toLocal();

    final day = local.day.toString().padLeft(2, '0');
    final month = local.month.toString().padLeft(2, '0');
    final year = local.year.toString();

    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');

    return '$day/$month/$year $hour:$minute';
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value, this.valueColor});

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 3,
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: valueColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BalanceError extends StatelessWidget {
  const _BalanceError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Icon(Icons.error_outline, size: 36),
            const SizedBox(height: 8),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Jaribu tena'),
            ),
          ],
        ),
      ),
    );
  }
}
