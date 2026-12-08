import 'package:flutter/material.dart';

import '../../application/capital_controller.dart';
import '../../domain/entities/master_capital.dart';

class EditMasterCapitalPage extends StatefulWidget {
  const EditMasterCapitalPage({
    super.key,
    required this.controller,
    this.capital,
  });

  final CapitalController controller;
  final MasterCapital? capital;

  @override
  State<EditMasterCapitalPage> createState() => _EditMasterCapitalPageState();
}

class _EditMasterCapitalPageState extends State<EditMasterCapitalPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amountController;
  late final TextEditingController _descriptionController;

  bool _isSaving = false;

  bool get _isEditing => widget.capital != null;

  @override
  void initState() {
    super.initState();

    _amountController = TextEditingController(
      text: widget.capital?.amount ?? '',
    );

    _descriptionController = TextEditingController(
      text: widget.capital?.description ?? '',
    );
  }

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  String? _validateAmount(String? value) {
    final amount = value?.trim() ?? '';

    if (amount.isEmpty) return 'Enter the capital amount';

    if (!RegExp(r'^\d+(\.\d+)?$').hasMatch(amount)) {
      return 'Enter a valid decimal amount';
    }

    if (amount == '0' || RegExp(r'^0+(\.0+)?$').hasMatch(amount)) {
      return 'Amount must be greater than zero';
    }

    return null;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate() || _isSaving) return;

    setState(() => _isSaving = true);

    final now = DateTime.now();
    final existing = widget.capital;

    final capital = MasterCapital(
      id: existing?.id ?? 'capital_${now.microsecondsSinceEpoch}',
      amount: _amountController.text.trim(),
      currency: existing?.currency ?? 'TZS',
      description: _emptyToNull(_descriptionController.text),
      createdBy: existing?.createdBy,
      updatedBy: existing?.updatedBy,
      createdAt: existing?.createdAt ?? now,
      updatedAt: now,
    );

    if (_isEditing) {
      await widget.controller.updateMasterCapital(capital);
    } else {
      await widget.controller.createMasterCapital(capital);
    }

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Master Capital' : 'Add Master Capital'),
      ),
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
                labelText: 'Capital amount',
                prefixText: 'TZS ',
                border: OutlineInputBorder(),
              ),
              validator: _validateAmount,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descriptionController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Description (optional)',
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
                  : Text(_isEditing ? 'Update capital' : 'Save capital'),
            ),
          ],
        ),
      ),
    );
  }
}
