import 'package:flutter/material.dart';

import '../../domain/entities/capital_injection.dart';
import '../../domain/entities/capital_movement.dart';
import '../../domain/entities/master_capital.dart';

class CapitalBreakdownCard extends StatelessWidget {
  const CapitalBreakdownCard({
    super.key,
    required this.masterCapitals,
    required this.injections,
    required this.movements,
  });

  final List<MasterCapital> masterCapitals;
  final List<CapitalInjection> injections;
  final List<CapitalMovement> movements;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Capital overview', style: theme.textTheme.titleMedium),
            const SizedBox(height: 16),
            _BreakdownRow(
              label: 'Master capital records',
              value: masterCapitals.length.toString(),
            ),
            const Divider(height: 24),
            _BreakdownRow(
              label: 'Capital injections',
              value: injections.length.toString(),
            ),
            const Divider(height: 24),
            _BreakdownRow(
              label: 'Capital movements',
              value: movements.length.toString(),
            ),
            const SizedBox(height: 12),
            Text(
              'Record counts only. This overview does not calculate '
              'a combined capital balance.',
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _BreakdownRow extends StatelessWidget {
  const _BreakdownRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(label)),
        Text(value, style: Theme.of(context).textTheme.titleMedium),
      ],
    );
  }
}
