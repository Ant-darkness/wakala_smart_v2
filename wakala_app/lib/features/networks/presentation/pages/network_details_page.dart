import 'package:flutter/material.dart';

import '../../domain/entities/mobile_network.dart';
import '../../domain/entities/network_float.dart';
import '../widgets/network_card.dart';
import '../widgets/network_float_card.dart';

class NetworkDetailsPage extends StatelessWidget {
  const NetworkDetailsPage({
    required this.network,
    required this.networkFloats,
    super.key,
  });

  final MobileNetwork network;
  final List<NetworkFloat> networkFloats;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(network.name)),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 12),
        children: [
          NetworkCard(network: network),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
            child: Text(
              'Network information',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Card(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _InformationRow(label: 'Network name', value: network.name),
                  const Divider(height: 24),
                  _InformationRow(label: 'Network code', value: network.code),
                  const Divider(height: 24),
                  _InformationRow(
                    label: 'Status',
                    value: network.isActive ? 'Active' : 'Inactive',
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
            child: Text(
              'Network float information',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          if (networkFloats.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: Text('No float information available.')),
            )
          else
            ...networkFloats.map(
              (networkFloat) => NetworkFloatCard(networkFloat: networkFloat),
            ),
        ],
      ),
    );
  }
}

class _InformationRow extends StatelessWidget {
  const _InformationRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        const SizedBox(width: 16),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
