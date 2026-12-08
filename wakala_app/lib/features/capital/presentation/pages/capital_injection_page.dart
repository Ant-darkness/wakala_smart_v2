import 'package:flutter/material.dart';

import '../../application/capital_controller.dart';
import '../../domain/entities/capital_injection.dart';

class CapitalInjectionPage extends StatefulWidget {
  const CapitalInjectionPage({super.key, required this.controller});

  final CapitalController controller;

  @override
  State<CapitalInjectionPage> createState() => _CapitalInjectionPageState();
}

class _CapitalInjectionPageState extends State<CapitalInjectionPage> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _sourceController = TextEditingController();
  final _referenceController = TextEditingController();
  final _notesController = TextEditingController();

  bool _isSaving = false;
  String _currency = 'TZS';

  @override
  void dispose() {
    _amountController.dispose();
    _sourceController.dispose();
    _referenceController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate() || _isSaving) return;

    setState(() => _isSaving = true);

    final now = DateTime.now();

    final injection = CapitalInjection(
      id: 'inj_${now.microsecondsSinceEpoch}',
      amount: _amountController.text.trim(),
      currency: _currency,
      source: _emptyToNull(_sourceController.text),
      referenceNumber: _emptyToNull(_referenceController.text),
      notes: _emptyToNull(_notesController.text),
      injectedAt: now,
      createdAt: now,
      updatedAt: now,
    );

    await widget.controller.createInjection(injection);

    if (!mounted) return;

    setState(() => _isSaving = false);

    if (widget.controller.errorMessage != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(widget.controller.errorMessage!)));
      return;
    }

    Navigator.of(context).pop();
  }

  String? _emptyToNull(String value) {
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  String? _validateAmount(String? value) {
    final amount = value?.trim() ?? '';

    if (amount.isEmpty) return 'Enter the amount';

    if (!RegExp(r'^\d+(\.\d+)?$').hasMatch(amount)) {
      return 'Enter a valid positive decimal amount';
    }

    if (double.tryParse(amount) == null || double.parse(amount) <= 0) {
      return 'Amount must be greater than zero';
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Capital Injection')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _amountController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Amount',
                border: OutlineInputBorder(),
              ),
              validator: _validateAmount,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _currency,
              decoration: const InputDecoration(
                labelText: 'Currency',
                border: OutlineInputBorder(),
              ),
              items: const [DropdownMenuItem(value: 'TZS', child: Text('TZS'))],
              onChanged: (value) {
                if (value != null) {
                  setState(() => _currency = value);
                }
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _sourceController,
              decoration: const InputDecoration(
                labelText: 'Source (optional)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _referenceController,
              decoration: const InputDecoration(
                labelText: 'Reference number (optional)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _notesController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Notes (optional)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _isSaving ? null : _save,
              child: _isSaving
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Save injection'),
            ),
          ],
        ),
      ),
    );
  }
}
