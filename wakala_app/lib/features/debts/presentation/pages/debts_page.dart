import 'package:flutter/material.dart';

import '../../application/debts_controller.dart';
import '../../domain/entities/debtor.dart';
import '../widgets/debtor_tile.dart';

class DebtsPage extends StatefulWidget {
  const DebtsPage({
    required this.controller,
    this.onDebtorTap,
    this.onViewOverdue,
    super.key,
  });

  final DebtsController controller;
  final ValueChanged<Debtor>? onDebtorTap;
  final VoidCallback? onViewOverdue;

  @override
  State<DebtsPage> createState() => _DebtsPageState();
}

class _DebtsPageState extends State<DebtsPage> {
  late final Stream<List<Debtor>> _debtorsStream;

  final TextEditingController _searchController = TextEditingController();

  List<Debtor>? _searchResults;
  bool _isSearching = false;
  String? _searchError;

  @override
  void initState() {
    super.initState();
    _debtorsStream = widget.controller.watchDebtors();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _search(String query) async {
    if (query.trim().isEmpty) {
      setState(() {
        _searchResults = null;
        _searchError = null;
        _isSearching = false;
      });
      return;
    }

    setState(() {
      _isSearching = true;
      _searchError = null;
    });

    try {
      final results = await widget.controller.search(query.trim());

      if (!mounted) return;

      setState(() {
        _searchResults = results;
        _isSearching = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _searchError = error.toString();
        _isSearching = false;
      });
    }
  }

  Future<void> _refresh() async {
    await widget.controller.refresh();
    await widget.controller.loadStatistics();
  }

  Widget _buildSummary(List<Debtor> debtors) {
    final unsettled = debtors.where((item) => item.isUnsettled).length;
    final overdue = debtors.where((item) => item.isOverdue).length;

    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Expanded(
            child: _SummaryCard(
              title: 'Madeni yote',
              value: debtors.length.toString(),
              icon: Icons.people_outline,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _SummaryCard(
              title: 'Hayajalipwa',
              value: unsettled.toString(),
              icon: Icons.pending_actions,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _SummaryCard(
              title: 'Yamechelewa',
              value: overdue.toString(),
              icon: Icons.warning_amber,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDebtorList(List<Debtor> debtors) {
    if (debtors.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Text('Hakuna taarifa za madeni zilizopatikana.'),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 24),
      itemCount: debtors.length,
      itemBuilder: (context, index) {
        final debtor = debtors[index];

        return DebtorTile(
          debtor: debtor,
          onTap: widget.onDebtorTap == null
              ? null
              : () => widget.onDebtorTap!(debtor),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Madeni'),
        actions: [
          IconButton(
            tooltip: 'Onyesha yaliyochelewa',
            onPressed: widget.onViewOverdue,
            icon: const Icon(Icons.warning_amber),
          ),
          IconButton(
            tooltip: 'Refresh',
            onPressed: _refresh,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
            child: TextField(
              controller: _searchController,
              textInputAction: TextInputAction.search,
              onSubmitted: _search,
              decoration: InputDecoration(
                hintText: 'Tafuta jina la mdaiwa...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  tooltip: 'Futa utafutaji',
                  onPressed: () {
                    _searchController.clear();
                    _search('');
                  },
                  icon: const Icon(Icons.clear),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          if (_isSearching) const LinearProgressIndicator(),
          if (_searchError != null)
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                'Imeshindikana kutafuta: $_searchError',
                style: const TextStyle(color: Colors.red),
              ),
            ),
          Expanded(
            child: StreamBuilder<List<Debtor>>(
              stream: _debtorsStream,
              initialData: widget.controller.debtors,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(
                    child: Text(
                      'Imeshindikana kupakia madeni: '
                      '${snapshot.error}',
                      textAlign: TextAlign.center,
                    ),
                  );
                }

                if (snapshot.connectionState == ConnectionState.waiting &&
                    !snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final debtors = _searchResults ?? snapshot.data ?? [];

                return Column(
                  children: [
                    _buildSummary(snapshot.data ?? debtors),
                    Expanded(child: _buildDebtorList(debtors)),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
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
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          children: [
            Icon(icon, size: 22),
            const SizedBox(height: 7),
            Text(
              value,
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 3),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
