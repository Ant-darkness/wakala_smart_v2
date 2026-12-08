import 'package:flutter/material.dart';

import '../../application/capital_controller.dart';
import '../../domain/entities/capital_movement.dart';
import '../../domain/entities/master_capital.dart';
import '../widgets/capital_breakdown_card.dart';
import '../widgets/capital_movement_tile.dart';
import 'capital_injection_page.dart';
import 'edit_master_capital_page.dart';

class CapitalPage extends StatefulWidget {
  const CapitalPage({super.key, required this.controller});

  final CapitalController controller;

  @override
  State<CapitalPage> createState() => _CapitalPageState();
}

class _CapitalPageState extends State<CapitalPage> {
  @override
  void initState() {
    super.initState();
    widget.controller.loadAll();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final controller = widget.controller;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Capital Management'),
            actions: [
              IconButton(
                tooltip: 'Refresh',
                onPressed: controller.isLoading ? null : controller.loadAll,
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
          body: RefreshIndicator(
            onRefresh: controller.loadAll,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (controller.errorMessage != null)
                  _ErrorBanner(
                    message: controller.errorMessage!,
                    onDismiss: controller.clearError,
                  ),
                if (controller.isLoading) const LinearProgressIndicator(),
                CapitalBreakdownCard(
                  masterCapitals: controller.masterCapitals,
                  injections: controller.injections,
                  movements: controller.movements,
                ),
                const SizedBox(height: 16),
                Text(
                  'Capital records',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                if (controller.masterCapitals.isEmpty)
                  const _EmptyState(message: 'No master capital records found.')
                else
                  ...controller.masterCapitals.map(
                    (capital) => Card(
                      child: ListTile(
                        leading: const Icon(Icons.account_balance),
                        title: Text('${capital.amount} ${capital.currency}'),
                        subtitle: Text(capital.description ?? 'Master capital'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => _openEditCapital(capital),
                      ),
                    ),
                  ),
                const SizedBox(height: 20),
                Text(
                  'Recent capital movements',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                if (controller.movements.isEmpty)
                  const _EmptyState(message: 'No capital movements found.')
                else
                  ...controller.movements.map(
                    (CapitalMovement movement) =>
                        CapitalMovementTile(movement: movement),
                  ),
                const SizedBox(height: 20),
                Text(
                  'Capital injections',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                if (controller.injections.isEmpty)
                  const _EmptyState(message: 'No capital injections found.')
                else
                  ...controller.injections.map(
                    (injection) => Card(
                      child: ListTile(
                        leading: const Icon(Icons.add_card),
                        title: Text(
                          '${injection.amount} ${injection.currency}',
                        ),
                        subtitle: Text(injection.source ?? 'Capital injection'),
                      ),
                    ),
                  ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: () => _openInjectionPage(),
                  icon: const Icon(Icons.add),
                  label: const Text('Record capital injection'),
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () => _openNewMasterCapital(),
                  icon: const Icon(Icons.account_balance_wallet),
                  label: const Text('Add master capital'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _openInjectionPage() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CapitalInjectionPage(controller: widget.controller),
      ),
    );
  }

  Future<void> _openNewMasterCapital() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => EditMasterCapitalPage(controller: widget.controller),
      ),
    );
  }

  Future<void> _openEditCapital(MasterCapital capital) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => EditMasterCapitalPage(
          controller: widget.controller,
          capital: capital,
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Center(child: Text(message, textAlign: TextAlign.center)),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message, required this.onDismiss});

  final String message;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Theme.of(context).colorScheme.errorContainer,
      child: ListTile(
        leading: const Icon(Icons.error_outline),
        title: Text(message),
        trailing: IconButton(
          onPressed: onDismiss,
          icon: const Icon(Icons.close),
        ),
      ),
    );
  }
}
