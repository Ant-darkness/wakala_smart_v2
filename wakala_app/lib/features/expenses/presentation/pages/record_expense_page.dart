import 'package:flutter/material.dart';

import '../../application/expenses_controller.dart';
import '../../domain/entities/expense.dart';

class RecordExpensePage extends StatefulWidget {
  const RecordExpensePage({
    required this.controller,
    required this.idGenerator,
    this.expense,
    this.createdBy,
    super.key,
  });

  final ExpensesController controller;

  /// Function inayotengeneza unique ID kwa matumizi mapya.
  final String Function() idGenerator;

  /// Ikiwa si null, ukurasa unatumika kuhariri matumizi yaliyopo.
  final Expense? expense;

  final String? createdBy;

  @override
  State<RecordExpensePage> createState() => _RecordExpensePageState();
}

class _RecordExpensePageState extends State<RecordExpensePage> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _categoryController;
  late final TextEditingController _amountController;
  late final TextEditingController _currencyController;
  late final TextEditingController _accountIdController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _paidToController;
  late final TextEditingController _receiptPathController;

  late DateTime _expenseAt;

  bool _isSaving = false;

  bool get _isEditing => widget.expense != null;

  @override
  void initState() {
    super.initState();

    final expense = widget.expense;

    _categoryController = TextEditingController(text: expense?.category ?? '');

    _amountController = TextEditingController(text: expense?.amount ?? '');

    _currencyController = TextEditingController(
      text: expense?.currency ?? 'TZS',
    );

    _accountIdController = TextEditingController(
      text: expense?.accountId ?? '',
    );

    _descriptionController = TextEditingController(
      text: expense?.description ?? '',
    );

    _paidToController = TextEditingController(text: expense?.paidTo ?? '');

    _receiptPathController = TextEditingController(
      text: expense?.receiptPath ?? '',
    );

    _expenseAt = expense?.expenseAt ?? DateTime.now();
  }

  @override
  void dispose() {
    _categoryController.dispose();
    _amountController.dispose();
    _currencyController.dispose();
    _accountIdController.dispose();
    _descriptionController.dispose();
    _paidToController.dispose();
    _receiptPathController.dispose();

    super.dispose();
  }

  Future<void> _selectExpenseDate() async {
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: _expenseAt,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      helpText: 'Chagua tarehe ya matumizi',
    );

    if (selectedDate == null || !mounted) return;

    setState(() {
      _expenseAt = DateTime(
        selectedDate.year,
        selectedDate.month,
        selectedDate.day,
        _expenseAt.hour,
        _expenseAt.minute,
        _expenseAt.second,
      );
    });
  }

  String? _optionalValue(TextEditingController controller) {
    final value = controller.text.trim();
    return value.isEmpty ? null : value;
  }

  Future<void> _saveExpense() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSaving = true;
    });

    final now = DateTime.now().toUtc();
    final existingExpense = widget.expense;

    final expense = Expense(
      id: existingExpense?.id ?? widget.idGenerator(),
      accountId: _optionalValue(_accountIdController),
      category: _categoryController.text.trim(),
      amount: _amountController.text.trim(),
      currency: _currencyController.text.trim(),
      description: _optionalValue(_descriptionController),
      paidTo: _optionalValue(_paidToController),
      receiptPath: _optionalValue(_receiptPathController),
      expenseAt: _expenseAt,
      createdBy: existingExpense?.createdBy ?? widget.createdBy,
      createdAt: existingExpense?.createdAt ?? now,
      updatedAt: now,
      deletedAt: null,
      syncStatus: existingExpense?.syncStatus ?? 'PENDING',
      syncVersion: existingExpense?.syncVersion ?? 1,
    );

    try {
      if (_isEditing) {
        await widget.controller.updateExpense(expense);
      } else {
        await widget.controller.createExpense(expense);
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEditing ? 'Matumizi yamehaririwa.' : 'Matumizi yamehifadhiwa.',
          ),
        ),
      );

      Navigator.pop(context, expense);
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Imeshindikana kuhifadhi matumizi: $error')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Hariri matumizi' : 'Rekodi matumizi'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _categoryController,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Category',
                hintText: 'Mfano: Kodi, usafiri...',
                prefixIcon: Icon(Icons.category_outlined),
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Ingiza category ya matumizi.';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _amountController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Kiasi',
                prefixIcon: Icon(Icons.payments_outlined),
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Ingiza kiasi cha matumizi.';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _currencyController,
              textCapitalization: TextCapitalization.characters,
              decoration: const InputDecoration(
                labelText: 'Currency',
                hintText: 'TZS',
                prefixIcon: Icon(Icons.currency_exchange),
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Ingiza currency.';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _accountIdController,
              decoration: const InputDecoration(
                labelText: 'Account ID (optional)',
                prefixIcon: Icon(Icons.account_balance_outlined),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descriptionController,
              maxLines: 3,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Maelezo (optional)',
                alignLabelWithHint: true,
                prefixIcon: Icon(Icons.description_outlined),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _paidToController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Amelipwa nani? (optional)',
                prefixIcon: Icon(Icons.person_outline),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: _selectExpenseDate,
              icon: const Icon(Icons.calendar_month),
              label: Text(
                'Tarehe: '
                '${_expenseAt.day.toString().padLeft(2, '0')}/'
                '${_expenseAt.month.toString().padLeft(2, '0')}/'
                '${_expenseAt.year}',
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _receiptPathController,
              decoration: const InputDecoration(
                labelText: 'Receipt path (optional)',
                hintText: 'Njia ya faili ya risiti',
                prefixIcon: Icon(Icons.attach_file),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 50,
              child: FilledButton.icon(
                onPressed: _isSaving ? null : _saveExpense,
                icon: _isSaving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.save_outlined),
                label: Text(
                  _isSaving
                      ? 'Inahifadhi...'
                      : _isEditing
                      ? 'Hifadhi mabadiliko'
                      : 'Hifadhi matumizi',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
