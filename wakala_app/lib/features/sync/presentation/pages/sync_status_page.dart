import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../sync/application/sync_controller.dart';

import '../widgets/sync_status_indicator.dart';

class SyncStatusPage extends StatelessWidget {
  const SyncStatusPage({required this.controller, super.key});

  final SyncController controller;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final state = controller.state;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Usawazishaji wa taarifa'),
            actions: [
              IconButton(
                tooltip: 'Refresh',
                onPressed: controller.refresh,
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
          body: RefreshIndicator(
            onRefresh: controller.refresh,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _StatusCard(state: state, onSync: controller.synchronize),
                const SizedBox(height: 16),
                _InformationCard(
                  title: 'Taarifa zinazosubiri',
                  value: state.pendingCount.toString(),
                  icon: Icons.pending_actions_outlined,
                ),
                const SizedBox(height: 12),
                _InformationCard(
                  title: 'Muunganisho',
                  value: state.isOnline ? 'Online' : 'Offline',
                  icon: state.isOnline ? Icons.wifi : Icons.wifi_off,
                ),
                const SizedBox(height: 12),
                _InformationCard(
                  title: 'Sync ya mwisho iliyofanikiwa',
                  value: state.lastSuccessfulSync == null
                      ? 'Bado haijafanyika'
                      : DateFormat('dd/MM/yyyy HH:mm')
                            .format(state.lastSuccessfulSync!.toLocal()),
                  icon: Icons.history,
                ),
                if (state.lastError != null) ...[
                  const SizedBox(height: 16),
                  _ErrorCard(message: state.lastError!),
                ],
                const SizedBox(height: 20),
                const Text(
                  'Muhimu',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Taarifa zako huhifadhiwa kwenye kifaa kwanza. '
                  'Zitajaribu kutumwa server muunganisho wa internet '
                  'utakapopatikana. Usifute data za app ili kujaribu '
                  'kutatua hitilafu ya synchronization.',
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({required this.state, required this.onSync});

  final SyncControllerState state;
  final VoidCallback onSync;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Hali ya synchronization',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
            ),
            const SizedBox(height: 14),
            SyncStatusIndicator(status: state.status, isOnline: state.isOnline),
            const SizedBox(height: 18),
            if (state.isSyncing) ...[
              const LinearProgressIndicator(),
              const SizedBox(height: 12),
            ],
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: state.isSyncing ? null : onSync,
                icon: state.isSyncing
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.sync),
                label: Text(
                  state.isSyncing ? 'Inasawazisha...' : 'Sawazisha sasa',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InformationCard extends StatelessWidget {
  const _InformationCard({
    required this.title,
    required this.value,
    required this.icon,
  });

  final String title;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Icon(icon),
        title: Text(title),
        subtitle: Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}

class _ErrorCard extends StatelessWidget {
  const _ErrorCard({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Theme.of(context).colorScheme.errorContainer,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.error_outline,
              color: Theme.of(context).colorScheme.onErrorContainer,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onErrorContainer,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
