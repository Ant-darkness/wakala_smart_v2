import 'package:flutter/material.dart';

import '../../application/accounts_controller.dart';
import '../../domain/entities/financial_account.dart';
import '../widgets/account_list_tile.dart';

class AccountsPage extends StatefulWidget {
  const AccountsPage({
    required this.controller,
    this.onAccountSelected,
    super.key,
  });

  final AccountsController controller;
  final ValueChanged<FinancialAccount>? onAccountSelected;

  @override
  State<AccountsPage> createState() => _AccountsPageState();
}

class _AccountsPageState extends State<AccountsPage> {
  @override
  void initState() {
    super.initState();
    widget.controller.loadAccounts();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final controller = widget.controller;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Akaunti'),
            actions: [
              IconButton(
                onPressed: controller.isLoading ? null : controller.refresh,
                tooltip: 'Refresh',
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
          body: _buildBody(controller),
        );
      },
    );
  }

  Widget _buildBody(AccountsController controller) {
    if (controller.isLoading && controller.accounts.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (controller.errorMessage != null && controller.accounts.isEmpty) {
      return _ErrorView(
        message: controller.errorMessage!,
        onRetry: controller.refresh,
      );
    }

    if (controller.accounts.isEmpty) {
      return RefreshIndicator(
        onRefresh: controller.refresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: const [
            SizedBox(height: 120),
            Icon(Icons.account_balance_wallet_outlined, size: 56),
            SizedBox(height: 16),
            Center(child: Text('Hakuna akaunti zilizopo kwa sasa.')),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: controller.refresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          _AccountSummary(
            total: controller.accounts.length,
            active: controller.activeCount,
            inactive: controller.inactiveCount,
          ),
          if (controller.errorMessage != null) ...[
            const SizedBox(height: 12),
            _InlineError(message: controller.errorMessage!),
          ],
          const SizedBox(height: 16),
          Text(
            'Orodha ya akaunti',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          ...controller.accounts.map(
            (account) => AccountListTile(
              account: account,
              onTap: widget.onAccountSelected == null
                  ? null
                  : () => widget.onAccountSelected!(account),
            ),
          ),
        ],
      ),
    );
  }
}

class _AccountSummary extends StatelessWidget {
  const _AccountSummary({
    required this.total,
    required this.active,
    required this.inactive,
  });

  final int total;
  final int active;
  final int inactive;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Muhtasari wa akaunti', style: theme.textTheme.titleMedium),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _SummaryValue(label: 'Jumla', value: total),
                ),
                Expanded(
                  child: _SummaryValue(label: 'Active', value: active),
                ),
                Expanded(
                  child: _SummaryValue(label: 'Inactive', value: inactive),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryValue extends StatelessWidget {
  const _SummaryValue({required this.label, required this.value});

  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value.toString(),
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(label, style: theme.textTheme.bodySmall),
      ],
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 48),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton.icon(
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

class _InlineError extends StatelessWidget {
  const _InlineError({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).colorScheme.errorContainer,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Text(
          message,
          style: TextStyle(
            color: Theme.of(context).colorScheme.onErrorContainer,
          ),
        ),
      ),
    );
  }
}
