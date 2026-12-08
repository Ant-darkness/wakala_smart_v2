import 'package:flutter/material.dart';

import '../widgets/account_type_card.dart';

class AccountTypeSelectionPage extends StatefulWidget {
  const AccountTypeSelectionPage({
    required this.onContinue,
    this.initialValue,
    super.key,
  });

  final ValueChanged<String> onContinue;
  final String? initialValue;

  @override
  State<AccountTypeSelectionPage> createState() =>
      _AccountTypeSelectionPageState();
}

class _AccountTypeSelectionPageState extends State<AccountTypeSelectionPage> {
  String? _selectedType;

  @override
  void initState() {
    super.initState();
    _selectedType = widget.initialValue;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Aina ya akaunti')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(22),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Unataka kutumia WAKALA SMART kama nani?',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Chagua aina ya akaunti inayoendana na jukumu lako.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 26),
                  AccountTypeCard(
                    title: 'Mmiliki wa biashara',
                    description:
                        'Simamia biashara na shughuli za mawakala wako.',
                    icon: Icons.business_rounded,
                    value: 'OWNER',
                    groupValue: _selectedType,
                    onTap: (value) {
                      setState(() => _selectedType = value);
                    },
                  ),
                  const SizedBox(height: 14),
                  AccountTypeCard(
                    title: 'Wakala',
                    description: 'Simamia shughuli zako za uwakala.',
                    icon: Icons.storefront_rounded,
                    value: 'AGENT',
                    groupValue: _selectedType,
                    onTap: (value) {
                      setState(() => _selectedType = value);
                    },
                  ),
                  const SizedBox(height: 28),
                  SizedBox(
                    height: 54,
                    child: FilledButton(
                      onPressed: _selectedType == null
                          ? null
                          : () => widget.onContinue(_selectedType!),
                      child: const Text('Endelea'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
