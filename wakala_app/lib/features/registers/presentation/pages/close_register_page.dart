import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';

import '../../domain/entities/daily_register.dart';

typedef SubmitActualCashCount = Future<void> Function(
  String actualBalance,
  String? notes,
);

class CloseRegisterPage extends StatefulWidget {
  const CloseRegisterPage({
    super.key,
    required this.register,
    required this.onSubmit,
  });

  final DailyRegister register;
  final SubmitActualCashCount onSubmit;

  @override
  State<CloseRegisterPage> createState() => _CloseRegisterPageState();
}

class _CloseRegisterPageState extends State<CloseRegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _actualBalanceController = TextEditingController();
  final _notesController = TextEditingController();

  bool _isSubmitting = false;

  @override
  void dispose() {
    _actualBalanceController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  String? _validateAmount(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Actual cash count is required.';
    }

    try {
      final amount = Decimal.parse(value.trim());

      if (amount < Decimal.zero) {
        return 'Amount cannot be negative.';
      }
    } catch (_) {
      return 'Enter a valid monetary amount.';
    }

    return null;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm cash count'),
        content: const Text(
          'Have you completed counting the actual cash '
          'available for this register?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() {
      _isSubmitting = true;
    });

    try {
      await widget.onSubmit(
        _actualBalanceController.text.trim(),
        _notesController.text.trim().isEmpty
            ? null
            : _notesController.text.trim(),
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Actual cash count submitted.')),
      );

      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to submit cash count: $error')),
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
    final register = widget.register;

    return Scaffold(
      appBar: AppBar(title: const Text('Close Daily Register')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Register date',
                        style: Theme.of(context).textTheme.labelMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        register.registerDate,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const Divider(height: 24),
                      Text('Opening balance: ${register.openingBalance}'),
                      const SizedBox(height: 8),
                      Text('Status: ${register.status}'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Actual cash count',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              const Text(
                'Count the actual cash available and enter the '
                'total amount below. Expected balance and variance '
                'will be calculated separately.',
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _actualBalanceController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Actual cash counted',
                  hintText: 'Enter actual amount',
                  border: OutlineInputBorder(),
                ),
                validator: _validateAmount,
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
                    : const Icon(Icons.lock),
                label: Text(
                  _isSubmitting ? 'Submitting...' : 'Submit cash count',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
