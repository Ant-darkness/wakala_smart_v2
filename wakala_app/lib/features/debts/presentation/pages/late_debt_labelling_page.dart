import 'package:flutter/material.dart';

import '../../application/debts_controller.dart';
import '../../domain/entities/debtor.dart';
import '../widgets/debtor_tile.dart';

class LateDebtLabellingPage extends StatefulWidget {
  const LateDebtLabellingPage({
    required this.controller,
    this.onDebtorTap,
    super.key,
  });

  final DebtsController controller;
  final ValueChanged<Debtor>? onDebtorTap;

  @override
  State<LateDebtLabellingPage> createState() => _LateDebtLabellingPageState();
}

class _LateDebtLabellingPageState extends State<LateDebtLabellingPage> {
  late Future<void> _loadFuture;

  @override
  void initState() {
    super.initState();
    _loadFuture = _loadOverdue();
  }

  Future<void> _loadOverdue() async {
    await widget.controller.loadOverdueDebtors();
  }

  Future<void> _refresh() async {
    setState(() {
      _loadFuture = _loadOverdue();
    });

    await _loadFuture;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Madeni yaliyochelewa'),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: _refresh,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: FutureBuilder<void>(
        future: _loadFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  'Imeshindikana kupakia madeni yaliyochelewa: '
                  '${snapshot.error}',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          final overdueDebtors = widget.controller.overdueDebtors;

          if (overdueDebtors.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.check_circle_outline,
                      size: 52,
                      color: Colors.green,
                    ),
                    SizedBox(height: 12),
                    Text(
                      'Hakuna deni lililochelewa kulipwa.',
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            );
          }

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(12),
                child: Card(
                  child: ListTile(
                    leading: const Icon(Icons.warning_amber, color: Colors.red),
                    title: const Text('Madeni yaliyochelewa'),
                    subtitle: const Text(
                      'Madeni ambayo tarehe yake ya mwisho '
                      'imepita na bado hayajalipwa.',
                    ),
                    trailing: Text(
                      overdueDebtors.length.toString(),
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: overdueDebtors.length,
                  itemBuilder: (context, index) {
                    final debtor = overdueDebtors[index];

                    return DebtorTile(
                      debtor: debtor,
                      onTap: widget.onDebtorTap == null
                          ? null
                          : () => widget.onDebtorTap!(debtor),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
