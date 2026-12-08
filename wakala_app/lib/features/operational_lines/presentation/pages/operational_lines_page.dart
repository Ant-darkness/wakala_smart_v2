import 'package:flutter/material.dart';

import '../../application/operational_lines_controller.dart';
import '../../domain/entities/operational_line.dart';
import '../widgets/operational_line_card.dart';
import 'add_operational_line_page.dart';

class OperationalLinesPage extends StatefulWidget {
  const OperationalLinesPage({required this.controller, super.key});

  final OperationalLinesController controller;

  @override
  State<OperationalLinesPage> createState() => _OperationalLinesPageState();
}

class _OperationalLinesPageState extends State<OperationalLinesPage> {
  @override
  void initState() {
    super.initState();
    widget.controller.loadLines();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Operational Lines'),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: widget.controller.isLoading
                ? null
                : widget.controller.refresh,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: widget.controller.isSaving ? null : _openAddPage,
        icon: const Icon(Icons.add),
        label: const Text('Add line'),
      ),
      body: AnimatedBuilder(
        animation: widget.controller,
        builder: (context, child) {
          final controller = widget.controller;

          if (controller.isLoading && controller.lines.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (controller.errorMessage != null && controller.lines.isEmpty) {
            return _ErrorView(
              message: controller.errorMessage!,
              onRetry: controller.refresh,
            );
          }

          if (controller.lines.isEmpty) {
            return const _EmptyView();
          }

          return RefreshIndicator(
            onRefresh: controller.refresh,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.only(top: 12, bottom: 96),
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                  child: _SummaryCard(
                    total: controller.lines.length,
                    active: controller.activeCount,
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
                ...controller.lines.map(
                  (line) => OperationalLineCard(
                    line: line,
                    isSaving: controller.isSaving,
                    onToggleActive: (value) => _toggleActive(line, value),
                    onDelete: () => _confirmDelete(line),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _openAddPage() async {
    final created = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (context) =>
            AddOperationalLinePage(controller: widget.controller),
      ),
    );

    if (created == true && mounted) {
      await widget.controller.refresh();
    }
  }

  Future<void> _toggleActive(OperationalLine line, bool isActive) async {
    final success = await widget.controller.setLineActive(
      id: line.id,
      isActive: isActive,
    );

    if (!mounted || success) return;

    _showMessage(
      widget.controller.errorMessage ?? 'Imeshindikana kubadilisha status.',
    );
  }

  Future<void> _confirmDelete(OperationalLine line) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete operational line?'),
          content: Text(
            'Una uhakika unataka kufuta "${line.name}"? '
            'Taarifa yake itawekwa kama deleted kwenye database.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    final success = await widget.controller.deleteLine(line.id);

    if (!mounted) return;

    _showMessage(
      success
          ? 'Operational line imefutwa.'
          : widget.controller.errorMessage ?? 'Imeshindikana kufuta line.',
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.total, required this.active});

  final int total;
  final int active;

  @override
  Widget build(BuildContext context) {
    //final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: _SummaryItem(
                label: 'Total lines',
                value: total.toString(),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _SummaryItem(
                label: 'Active lines',
                value: active.toString(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryItem extends StatelessWidget {
  const _SummaryItem({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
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
            Icon(Icons.category_outlined, size: 48),
            SizedBox(height: 12),
            Text('No operational lines found.'),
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
