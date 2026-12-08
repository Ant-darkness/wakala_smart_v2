import 'package:flutter/material.dart';

import '../../application/operational_lines_controller.dart';
import '../../domain/entities/operational_line.dart';

class AddOperationalLinePage extends StatefulWidget {
  const AddOperationalLinePage({required this.controller, super.key});

  final OperationalLinesController controller;

  @override
  State<AddOperationalLinePage> createState() => _AddOperationalLinePageState();
}

class _AddOperationalLinePageState extends State<AddOperationalLinePage> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _codeController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _commissionRateController = TextEditingController(text: '0');

  @override
  void dispose() {
    _nameController.dispose();
    _codeController.dispose();
    _descriptionController.dispose();
    _commissionRateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Operational Line')),
      body: AnimatedBuilder(
        animation: widget.controller,
        builder: (context, child) {
          return Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                TextFormField(
                  controller: _nameController,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Operational line name',
                    hintText: 'Enter line name',
                    prefixIcon: Icon(Icons.category_outlined),
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Jina la operational line linahitajika.';
                    }

                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _codeController,
                  textCapitalization: TextCapitalization.characters,
                  decoration: const InputDecoration(
                    labelText: 'Code (optional)',
                    hintText: 'Enter code',
                    prefixIcon: Icon(Icons.tag),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _descriptionController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Description (optional)',
                    hintText: 'Describe this operational line',
                    alignLabelWithHint: true,
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _commissionRateController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Commission rate',
                    hintText: 'e.g. 2.5',
                    prefixIcon: Icon(Icons.percent),
                    border: OutlineInputBorder(),
                    helperText: 'Ingiza kiwango cha commission.',
                  ),
                  validator: _validateCommissionRate,
                ),
                if (widget.controller.errorMessage != null) ...[
                  const SizedBox(height: 16),
                  Text(
                    widget.controller.errorMessage!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: widget.controller.isSaving ? null : _save,
                  icon: widget.controller.isSaving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.save_outlined),
                  label: Text(
                    widget.controller.isSaving
                        ? 'Saving...'
                        : 'Save operational line',
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  String? _validateCommissionRate(String? value) {
    final input = value?.trim() ?? '';

    if (input.isEmpty) {
      return 'Commission rate inahitajika.';
    }

    final normalized = input.replaceAll(',', '.');

    final decimalPattern = RegExp(r'^\d+(\.\d+)?$');

    if (!decimalPattern.hasMatch(normalized)) {
      return 'Weka kiwango sahihi cha decimal, mfano 2.5.';
    }

    return null;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final now = DateTime.now();

    final normalizedRate = _commissionRateController.text.trim().replaceAll(
      ',',
      '.',
    );

    final line = OperationalLine(
      id: _generateId(now),
      name: _nameController.text.trim(),
      code: _emptyToNull(_codeController.text),
      description: _emptyToNull(_descriptionController.text),
      commissionRate: normalizedRate,
      status: 'ACTIVE',
      isActive: true,
      createdAt: now,
      updatedAt: now,
    );

    final success = await widget.controller.createLine(line);

    if (!mounted) return;

    if (success) {
      Navigator.of(context).pop(true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.controller.errorMessage ??
                'Imeshindikana kuhifadhi operational line.',
          ),
        ),
      );
    }
  }

  String? _emptyToNull(String value) {
    final trimmed = value.trim();

    return trimmed.isEmpty ? null : trimmed;
  }

  String _generateId(DateTime now) {
    return 'op_${now.microsecondsSinceEpoch}';
  }
}
