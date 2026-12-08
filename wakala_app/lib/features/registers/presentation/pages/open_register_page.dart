import 'package:flutter/material.dart';

import '../../application/registers_controller.dart';
import '../../domain/entities/daily_register.dart';

class OpenRegisterPage extends StatefulWidget {
  const OpenRegisterPage({
    super.key,
    required this.controller,
    required this.idGenerator,
    required this.openedBy,
  });

  final RegistersController controller;
  final String Function() idGenerator;
  final String openedBy;

  @override
  State<OpenRegisterPage> createState() => _OpenRegisterPageState();
}

class _OpenRegisterPageState extends State<OpenRegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _openingBalanceController = TextEditingController();
  final _notesController = TextEditingController();

  DateTime _registerDate = DateTime.now();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _openingBalanceController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  String _dateKey(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');

    return '$year-$month-$day';
  }

  Future<void> _selectDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _registerDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (selected == null || !mounted) return;

    setState(() {
      _registerDate = selected;
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSubmitting = true;
    });

    try {
      final date = _dateKey(_registerDate);

      final existingRegister = await widget.controller.getRegisterByDate(date);

      if (existingRegister != null) {
        throw StateError('A register already exists for $date.');
      }

      final now = DateTime.now();

      final register = DailyRegister(
        id: widget.idGenerator(),
        registerDate: date,
        openingBalance: _openingBalanceController.text.trim(),
        status: 'OPEN',
        openedBy: widget.openedBy,
        openedAt: now,
        notes: _notesController.text.trim().isEmpty
            ? null
            : _notesController.text.trim(),
        createdAt: now,
        updatedAt: now,
        syncStatus: 'PENDING',
        syncVersion: 1,
      );

      await widget.controller.createRegister(register);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Register opened successfully.')),
      );

      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to open register: $error')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Open Daily Register')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                'Register details',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 20),
              InkWell(
                onTap: _isSubmitting ? null : _selectDate,
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Register date',
                    border: OutlineInputBorder(),
                    suffixIcon: Icon(Icons.calendar_today),
                  ),
                  child: Text(_dateKey(_registerDate)),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _openingBalanceController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Opening balance',
                  hintText: 'Enter opening balance',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Opening balance is required.';
                  }

                  if (double.tryParse(value.trim()) == null) {
                    return 'Enter a valid numeric amount.';
                  }

                  if (double.parse(value.trim()) < 0) {
                    return 'Opening balance cannot be negative.';
                  }

                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _notesController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Notes (optional)',
                  border: OutlineInputBorder(),
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: _isSubmitting ? null : _submit,
                icon: _isSubmitting
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.lock_open),
                label: Text(_isSubmitting ? 'Opening...' : 'Open register'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
