import 'package:flutter/material.dart';

import '../../domain/entities/financial_account.dart';

class AccountListTile extends StatelessWidget {
  const AccountListTile({required this.account, this.onTap, super.key});

  final FinancialAccount account;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          child: Icon(
            account.accountType.isCash
                ? Icons.account_balance_wallet_outlined
                : Icons.account_balance_outlined,
          ),
        ),
        title: Text(account.name, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text('${account.accountType.displayName} • ${account.currency}'),
            if (account.description != null &&
                account.description!.trim().isNotEmpty) ...[
              const SizedBox(height: 2),
              Text(
                account.description!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
            const SizedBox(height: 6),
            Text(
              account.isActive ? 'Active' : 'Inactive',
              style: theme.textTheme.labelSmall?.copyWith(
                color: account.isActive
                    ? Colors.green
                    : theme.colorScheme.error,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '${account.currentBalance} ${account.currency}',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            const Icon(Icons.chevron_right, size: 20),
          ],
        ),
      ),
    );
  }
}
