import 'package:flutter/material.dart';

import '../../application/expenses_controller.dart';
import '../../domain/entities/expense.dart';
import '../widgets/expense_summary_cards.dart';
import '../widgets/expense_tile.dart';

class ExpensesPage extends StatefulWidget {
  const ExpensesPage({
    required this.controller,
    this.onAddExpense,
    this.onExpenseTap,
    super.key,
  });

  final ExpensesController controller;
  final VoidCallback? onAddExpense;
  final ValueChanged<Expense>? onExpenseTap;

  @override
  State<ExpensesPage> createState() => _ExpensesPageState();
}

class _ExpensesPageState extends State<ExpensesPage> {
  late final Stream<List<Expense>> _expensesStream;

  final TextEditingController _searchController = TextEditingController();

  String _query = '';

  @override
  void initState() {
    super.initState();
    _expensesStream = widget.controller.watchExpenses();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Expense> _filterExpenses(List<Expense> expenses) {
    final query = _query.trim().toLowerCase();

    if (query.isEmpty) return expenses;

    return expenses.where((expense) {
      return expense.category.toLowerCase().contains(query) ||
          (expense.description?.toLowerCase().contains(query) ?? false) ||
          (expense.paidTo?.toLowerCase().contains(query) ?? false) ||
          expense.amount.toLowerCase().contains(query);
    }).toList();
  }

  Future<void> _refresh() async {
    await widget.controller.refresh();
  }

  Future<void> _confirmDelete(Expense expense) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Futa matumizi'),
          content: Text(
            'Una uhakika unataka kufuta matumizi ya '
            '${expense.category}?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Ghairi'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Futa'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    try {
      await widget.controller.deleteExpense(expense.id);

      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Matumizi yamefutwa.')));
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Imeshindikana kufuta matumizi: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Matumizi'),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: _refresh,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      floatingActionButton: widget.onAddExpense == null
          ? null
          : FloatingActionButton.extended(
              onPressed: widget.onAddExpense,
              icon: const Icon(Icons.add),
              label: const Text('Rekodi matumizi'),
            ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
            child: TextField(
              controller: _searchController,
              onChanged: (value) {
                setState(() {
                  _query = value;
                });
              },
              decoration: InputDecoration(
                hintText: 'Tafuta matumizi...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  tooltip: 'Futa utafutaji',
                  onPressed: () {
                    _searchController.clear();
                    setState(() {
                      _query = '';
                    });
                  },
                  icon: const Icon(Icons.clear),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          Expanded(
            child: StreamBuilder<List<Expense>>(
              stream: _expensesStream,
              initialData: widget.controller.expenses,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Text(
                        'Imeshindikana kupakia matumizi: '
                        '${snapshot.error}',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                }

                if (snapshot.connectionState == ConnectionState.waiting &&
                    !snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final allExpenses = snapshot.data ?? [];
                final filteredExpenses = _filterExpenses(allExpenses);

                return RefreshIndicator(
                  onRefresh: _refresh,
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.only(bottom: 90),
                    children: [
                      ExpenseSummaryCards(expenses: allExpenses),
                      if (filteredExpenses.isEmpty)
                        const Padding(
                          padding: EdgeInsets.all(32),
                          child: Center(
                            child: Text(
                              'Hakuna matumizi yaliyopatikana.',
                              textAlign: TextAlign.center,
                            ),
                          ),
                        )
                      else
                        ...filteredExpenses.map(
                          (expense) => ExpenseTile(
                            expense: expense,
                            onTap: widget.onExpenseTap == null
                                ? null
                                : () => widget.onExpenseTap!(expense),
                            onDelete: () => _confirmDelete(expense),
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
