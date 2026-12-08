import 'package:flutter/material.dart';

class EditFloatsPage extends StatefulWidget {
  const EditFloatsPage({
    super.key,
    required this.networkId,
    required this.networkName,
    required this.currentAmount,
    required this.onSave,
  });

  final String networkId;
  final String networkName;
  final String currentAmount;

  /// The parent must validate permissions and persist the float locally.
  final Future<void> Function({
    required String networkId,
    required String amount,
    required String reason,
  })
  onSave;

  @override
  State<EditFloatsPage> createState() => _EditFloatsPageState();
}

class _EditFloatsPageState extends State<EditFloatsPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amountController;
  final _reasonController = TextEditingController();

  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _amountController = TextEditingController(text: widget.currentAmount);
  }

  @override
  void dispose() {
    _amountController.dispose();
    _reasonController.dispose();
    super.dispose();
  }

  String? _validateAmount(String? value) {
    final amount = value?.trim() ?? '';

    if (amount.isEmpty) return 'Enter the new float amount';

    if (!RegExp(r'^\d+(\.\d+)?$').hasMatch(amount)) {
      return 'Enter a valid decimal amount';
    }

    return null;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate() || _isSaving) return;

    if (_reasonController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('A reason is required for this change')),
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      await widget.onSave(
        networkId: widget.networkId,
        amount: _amountController.text.trim(),
        reason: _reasonController.text.trim(),
      );

      if (!mounted) return;

      Navigator.of(context).pop();
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Unable to update float: $error')));
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Edit ${widget.networkName} Float')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('Network: ${widget.networkName}'),
            const SizedBox(height: 16),
            Text(
              'Current amount: ${widget.currentAmount}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _amountController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'New float amount',
                border: OutlineInputBorder(),
              ),
              validator: _validateAmount,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _reasonController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Reason for change',
                border: OutlineInputBorder(),
              ),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Enter a reason'
                  : null,
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _isSaving ? null : _save,
              child: _isSaving
                  ? const CircularProgressIndicator()
                  : const Text('Save float change'),
            ),
          ],
        ),
      ),
    );
  }
}
