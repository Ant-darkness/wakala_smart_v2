import 'package:flutter/material.dart';

import '../../domain/entities/expense.dart';

class ExpenseSummaryCards extends StatelessWidget {
  const ExpenseSummaryCards({required this.expenses, super.key});

  final List<Expense> expenses;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();

    final currentMonthCount = expenses.where((expense) {
      return expense.expenseAt.year == now.year &&
          expense.expenseAt.month == now.month;
    }).length;

    final categories = expenses
        .map((expense) => expense.category.trim())
        .where((category) => category.isNotEmpty)
        .toSet()
        .length;

    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Expanded(
            child: _SummaryCard(
              title: 'Matumizi yote',
              value: expenses.length.toString(),
              icon: Icons.receipt_long,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _SummaryCard(
              title: 'Mwezi huu',
              value: currentMonthCount.toString(),
              icon: Icons.calendar_month,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _SummaryCard(
              title: 'Categories',
              value: categories.toString(),
              icon: Icons.category_outlined,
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
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
        child: Column(
          children: [
            Icon(icon, size: 22),
            const SizedBox(height: 8),
            Text(
              value,
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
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
