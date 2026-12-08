import 'package:flutter/material.dart';

class CashOnHandThresholdPage extends StatefulWidget {
  const CashOnHandThresholdPage({
    super.key,
    this.currentThreshold,
    required this.onSave,
  });

  final String? currentThreshold;

  /// The parent must persist the value in the appropriate local table.
  final Future<void> Function(String threshold) onSave;

  @override
  State<CashOnHandThresholdPage> createState() =>
      _CashOnHandThresholdPageState();
}

class _CashOnHandThresholdPageState extends State<CashOnHandThresholdPage> {
  late final TextEditingController _thresholdController;
  final _formKey = GlobalKey<FormState>();

  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _thresholdController = TextEditingController(
      text: widget.currentThreshold ?? '',
    );
  }

  @override
  void dispose() {
    _thresholdController.dispose();
    super.dispose();
  }

  String? _validateThreshold(String? value) {
    final input = value?.trim() ?? '';

    if (input.isEmpty) return 'Enter a threshold amount';

    if (!RegExp(r'^\d+(\.\d+)?$').hasMatch(input)) {
      return 'Enter a valid decimal amount';
    }

    return null;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate() || _isSaving) return;

    setState(() => _isSaving = true);

    try {
      await widget.onSave(_thresholdController.text.trim());

      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Threshold saved')));
      Navigator.of(context).pop();
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to save threshold: $error')),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cash-on-hand Threshold')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'Set the cash-on-hand threshold according to the '
              'approved business policy.',
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _thresholdController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Threshold amount',
                prefixText: 'TZS ',
                border: OutlineInputBorder(),
              ),
              validator: _validateThreshold,
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _isSaving ? null : _save,
              child: _isSaving
                  ? const CircularProgressIndicator()
                  : const Text('Save threshold'),
            ),
          ],
        ),
      ),
    );
  }
}
