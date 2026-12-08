import 'package:flutter/material.dart';

class ShellAccountOption {
  const ShellAccountOption({
    required this.id,
    required this.name,
    this.subtitle,
  });

  final String id;
  final String name;
  final String? subtitle;
}

class AccountSwitcher extends StatelessWidget {
  const AccountSwitcher({
    required this.accounts,
    this.selectedAccountId,
    this.onAccountSelected,
    this.title = 'Akaunti',
    super.key,
  });

  final List<ShellAccountOption> accounts;
  final String? selectedAccountId;
  final ValueChanged<ShellAccountOption>? onAccountSelected;
  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final selected = accounts.where(
      (account) => account.id == selectedAccountId,
    );

    final currentAccount = selected.isEmpty ? null : selected.first;

    return PopupMenuButton<ShellAccountOption>(
      enabled: accounts.isNotEmpty && onAccountSelected != null,
      tooltip: 'Badilisha akaunti',
      onSelected: onAccountSelected,
      itemBuilder: (context) => accounts
          .map(
            (account) => PopupMenuItem<ShellAccountOption>(
              value: account,
              child: Row(
                children: [
                  Icon(
                    account.id == selectedAccountId
                        ? Icons.radio_button_checked
                        : Icons.radio_button_unchecked,
                    color: account.id == selectedAccountId
                        ? colors.primary
                        : colors.onSurfaceVariant,
                    size: 19,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          account.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (account.subtitle != null)
                          Text(
                            account.subtitle!,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          )
          .toList(),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: colors.surfaceContainerHighest.withValues(alpha: 0.55),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: colors.outlineVariant.withValues(alpha: 0.5),
          ),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 19,
              backgroundColor: colors.primary.withValues(alpha: 0.12),
              child: Icon(
                Icons.account_balance_wallet_outlined,
                color: colors.primary,
                size: 20,
              ),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    currentAccount?.name ?? 'Hakuna akaunti iliyochaguliwa',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            if (accounts.isNotEmpty)
              Icon(
                Icons.keyboard_arrow_down_rounded,
                color: colors.onSurfaceVariant,
              ),
          ],
        ),
      ),
    );
  }
}
