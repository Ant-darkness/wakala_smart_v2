import 'package:flutter/material.dart';

class RecordTransactionPage extends StatefulWidget {
  const RecordTransactionPage({
    required this.onSubmit,
    this.initialCategory,
    this.initialDescription,
    this.initialReferenceNumber,
    this.isSubmitting = false,
    super.key,
  });

  /// Callback ya kukabidhi taarifa kwa application layer.
  /// Validation ya account, permission, transaction rules na
  /// amount inapaswa kufanywa na application/domain layer.
  final Future<void> Function({
    required String transactionType,
    required String category,
    required String amount,
    required String currency,
    String? description,
    String? referenceNumber,
    String? counterpartyName,
    String? counterpartyPhone,
  })
  onSubmit;

  final String? initialCategory;
  final String? initialDescription;
  final String? initialReferenceNumber;
  final bool isSubmitting;

  @override
  State<RecordTransactionPage> createState() => _RecordTransactionPageState();
}

class _RecordTransactionPageState extends State<RecordTransactionPage> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _categoryController;
  late final TextEditingController _amountController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _referenceController;
  late final TextEditingController _counterpartyNameController;
  late final TextEditingController _counterpartyPhoneController;

  String _transactionType = 'INCOME';
  String _currency = 'TZS';

  @override
  void initState() {
    super.initState();

    _categoryController = TextEditingController(
      text: widget.initialCategory ?? '',
    );
    _amountController = TextEditingController();
    _descriptionController = TextEditingController(
      text: widget.initialDescription ?? '',
    );
    _referenceController = TextEditingController(
      text: widget.initialReferenceNumber ?? '',
    );
    _counterpartyNameController = TextEditingController();
    _counterpartyPhoneController = TextEditingController();
  }

  @override
  void dispose() {
    _categoryController.dispose();
    _amountController.dispose();
    _descriptionController.dispose();
    _referenceController.dispose();
    _counterpartyNameController.dispose();
    _counterpartyPhoneController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (widget.isSubmitting || !_formKey.currentState!.validate()) {
      return;
    }

    await widget.onSubmit(
      transactionType: _transactionType,
      category: _categoryController.text.trim(),
      amount: _amountController.text.trim(),
      currency: _currency,
      description: _optionalValue(_descriptionController.text),
      referenceNumber: _optionalValue(_referenceController.text),
      counterpartyName: _optionalValue(_counterpartyNameController.text),
      counterpartyPhone: _optionalValue(_counterpartyPhoneController.text),
    );
  }

  String? _optionalValue(String value) {
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  String? _requiredValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Sehemu hii inahitajika.';
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Rekodi Transaction')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              DropdownButtonFormField<String>(
                initialValue: _transactionType,
                decoration: const InputDecoration(
                  labelText: 'Aina ya transaction',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(value: 'INCOME', child: Text('Income')),
                  DropdownMenuItem(value: 'EXPENSE', child: Text('Expense')),
                  DropdownMenuItem(value: 'TRANSFER', child: Text('Transfer')),
                ],
                onChanged: widget.isSubmitting
                    ? null
                    : (value) {
                        if (value != null) {
                          setState(() {
                            _transactionType = value;
                          });
                        }
                      },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _categoryController,
                enabled: !widget.isSubmitting,
                decoration: const InputDecoration(
                  labelText: 'Category',
                  border: OutlineInputBorder(),
                ),
                validator: _requiredValidator,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _amountController,
                enabled: !widget.isSubmitting,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Amount',
                  border: OutlineInputBorder(),
                ),
                validator: _requiredValidator,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _currency,
                decoration: const InputDecoration(
                  labelText: 'Currency',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(value: 'TZS', child: Text('TZS')),
                ],
                onChanged: widget.isSubmitting
                    ? null
                    : (value) {
                        if (value != null) {
                          setState(() {
                            _currency = value;
                          });
                        }
                      },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                enabled: !widget.isSubmitting,
                decoration: const InputDecoration(
                  labelText: 'Description (hiari)',
                  border: OutlineInputBorder(),
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _referenceController,
                enabled: !widget.isSubmitting,
                decoration: const InputDecoration(
                  labelText: 'Reference number (hiari)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _counterpartyNameController,
                enabled: !widget.isSubmitting,
                decoration: const InputDecoration(
                  labelText: 'Counterparty name (hiari)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _counterpartyPhoneController,
                enabled: !widget.isSubmitting,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Counterparty phone (hiari)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: widget.isSubmitting ? null : _submit,
                child: widget.isSubmitting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Endelea'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
