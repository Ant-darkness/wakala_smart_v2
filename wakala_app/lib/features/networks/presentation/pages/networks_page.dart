import 'package:flutter/material.dart';

import '../../application/networks_controller.dart';
import '../../domain/entities/mobile_network.dart';
import '../widgets/network_card.dart';
import 'network_details_page.dart';

class NetworksPage extends StatefulWidget {
  const NetworksPage({required this.controller, super.key});

  final NetworksController controller;

  @override
  State<NetworksPage> createState() => _NetworksPageState();
}

class _NetworksPageState extends State<NetworksPage> {
  @override
  void initState() {
    super.initState();
    widget.controller.loadAll();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Networks'),
        actions: [
          IconButton(
            onPressed: widget.controller.isLoading
                ? null
                : () => widget.controller.loadAll(forceRefresh: true),
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: AnimatedBuilder(
        animation: widget.controller,
        builder: (context, child) {
          final controller = widget.controller;

          if (controller.isLoading && controller.networks.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (controller.errorMessage != null && controller.networks.isEmpty) {
            return _ErrorView(
              message: controller.errorMessage!,
              onRetry: () => controller.loadAll(forceRefresh: true),
            );
          }

          if (controller.networks.isEmpty) {
            return const _EmptyView();
          }

          return RefreshIndicator(
            onRefresh: () => controller.loadAll(forceRefresh: true),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(vertical: 12),
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                  child: Text(
                    'Available mobile networks',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                if (controller.errorMessage != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                    child: Text(
                      controller.errorMessage!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),
                ...controller.networks.map(
                  (network) => NetworkCard(
                    network: network,
                    onTap: () => _openDetails(network),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _openDetails(MobileNetwork network) {
    final floats = widget.controller.getFloatsForNetwork(network.id);

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) =>
            NetworkDetailsPage(network: network, networkFloats: floats),
      ),
    );
  }
}

class _EmptyView extends StatelessWidget {
  const _EmptyView();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.network_check, size: 48),
            SizedBox(height: 12),
            Text('No networks available.'),
          ],
        ),
      ),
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
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
