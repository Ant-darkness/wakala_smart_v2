import 'package:flutter/material.dart';

class FloatShiftPage extends StatefulWidget {
  const FloatShiftPage({
    super.key,
    required this.networks,
    required this.onSave,
  });

  /// Network identifiers mapped to their display names.
  final Map<String, String> networks;

  /// The parent must validate and persist the shift locally.
  final Future<void> Function({
    required String sourceNetworkId,
    required String destinationNetworkId,
    required String amount,
    required String reason,
  })
  onSave;

  @override
  State<FloatShiftPage> createState() => _FloatShiftPageState();
}

class _FloatShiftPageState extends State<FloatShiftPage> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _reasonController = TextEditingController();

  String? _sourceNetworkId;
  String? _destinationNetworkId;
  bool _isSaving = false;

  @override
  void dispose() {
    _amountController.dispose();
    _reasonController.dispose();
    super.dispose();
  }

  String? _validateAmount(String? value) {
    final amount = value?.trim() ?? '';

    if (amount.isEmpty) return 'Enter the shift amount';

    if (!RegExp(r'^\d+(\.\d+)?$').hasMatch(amount)) {
      return 'Enter a valid decimal amount';
    }

    if (RegExp(r'^0+(\.0+)?$').hasMatch(amount)) {
      return 'Amount must be greater than zero';
    }

    return null;
  }

  String? _validateSource(String? value) {
    if (value == null || value.isEmpty) {
      return 'Select the source network';
    }

    return null;
  }

  String? _validateDestination(String? value) {
    if (value == null || value.isEmpty) {
      return 'Select the destination network';
    }

    if (value == _sourceNetworkId) {
      return 'Source and destination must be different';
    }

    return null;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate() || _isSaving) return;

    setState(() => _isSaving = true);

    try {
      await widget.onSave(
        sourceNetworkId: _sourceNetworkId!,
        destinationNetworkId: _destinationNetworkId!,
        amount: _amountController.text.trim(),
        reason: _reasonController.text.trim(),
      );

      if (!mounted) return;

      Navigator.of(context).pop();
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Unable to shift float: $error')));
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final networkItems = widget.networks.entries
        .map(
          (entry) => DropdownMenuItem<String>(
            value: entry.key,
            child: Text(entry.value),
          ),
        )
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Float Shift')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            DropdownButtonFormField<String>(
              initialValue: _sourceNetworkId,
              decoration: const InputDecoration(
                labelText: 'From network',
                border: OutlineInputBorder(),
              ),
              items: networkItems,
              validator: _validateSource,
              onChanged: (value) {
                setState(() => _sourceNetworkId = value);
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _destinationNetworkId,
              decoration: const InputDecoration(
                labelText: 'To network',
                border: OutlineInputBorder(),
              ),
              items: networkItems,
              validator: _validateDestination,
              onChanged: (value) {
                setState(() => _destinationNetworkId = value);
              },
            ),
            const SizedBox(height: 16),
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
            TextFormField(
              controller: _reasonController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Reason for shift',
                border: OutlineInputBorder(),
              ),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Enter a reason'
                  : null,
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _isSaving || widget.networks.length < 2 ? null : _save,
              child: _isSaving
                  ? const CircularProgressIndicator()
                  : const Text('Submit float shift'),
            ),
            if (widget.networks.length < 2)
              const Padding(
                padding: EdgeInsets.only(top: 12),
                child: Text(
                  'At least two networks are required for a float shift.',
                  textAlign: TextAlign.center,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
