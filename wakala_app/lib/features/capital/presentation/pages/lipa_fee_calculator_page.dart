import 'package:flutter/material.dart';

import '../../application/lipa_fees_controller.dart';
import '../../domain/entities/lipa_fee_rule.dart';

class LipaFeeCalculatorPage extends StatefulWidget {
  const LipaFeeCalculatorPage({
    super.key,
    required this.controller,
    required this.calculateFee,
  });

  final LipaFeesController controller;

  /// Must implement the verified fee calculation contract.
  /// Returns the calculated fee as a decimal string.
  final Future<String> Function({
    required String amount,
    required LipaFeeRule rule,
  })
  calculateFee;

  @override
  State<LipaFeeCalculatorPage> createState() => _LipaFeeCalculatorPageState();
}

class _LipaFeeCalculatorPageState extends State<LipaFeeCalculatorPage> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();

  LipaFeeRule? _selectedRule;
  String? _calculatedFee;
  String? _calculationError;
  bool _isCalculating = false;

  @override
  void initState() {
    super.initState();
    widget.controller.loadActiveRules();
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  String? _validateAmount(String? value) {
    final amount = value?.trim() ?? '';

    if (amount.isEmpty) return 'Enter the transaction amount';

    if (!RegExp(r'^\d+(\.\d+)?$').hasMatch(amount)) {
      return 'Enter a valid decimal amount';
    }

    if (RegExp(r'^0+(\.0+)?$').hasMatch(amount)) {
      return 'Amount must be greater than zero';
    }

    return null;
  }

  Future<void> _calculate() async {
    if (!_formKey.currentState!.validate() || _isCalculating) return;

    if (_selectedRule == null) {
      setState(() {
        _calculationError = 'Select a fee rule first';
        _calculatedFee = null;
      });
      return;
    }

    setState(() {
      _isCalculating = true;
      _calculatedFee = null;
      _calculationError = null;
    });

    try {
      final fee = await widget.calculateFee(
        amount: _amountController.text.trim(),
        rule: _selectedRule!,
      );

      if (!mounted) return;

      setState(() => _calculatedFee = fee);
    } catch (error) {
      if (!mounted) return;

      setState(() => _calculationError = error.toString());
    } finally {
      if (mounted) {
        setState(() => _isCalculating = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final rules = widget.controller.activeRules;

        return Scaffold(
          appBar: AppBar(title: const Text('Lipa Fee Calculator')),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (widget.controller.isLoading) const LinearProgressIndicator(),
              if (widget.controller.errorMessage != null)
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.error_outline),
                    title: Text(widget.controller.errorMessage!),
                  ),
                ),
              Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    DropdownButtonFormField<LipaFeeRule>(
                      initialValue: _selectedRule,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Fee rule',
                        border: OutlineInputBorder(),
                      ),
                      items: rules
                          .map(
                            (rule) => DropdownMenuItem<LipaFeeRule>(
                              value: rule,
                              child: Text(rule.ruleName),
                            ),
                          )
                          .toList(),
                      onChanged: (rule) {
                        setState(() {
                          _selectedRule = rule;
                          _calculatedFee = null;
                          _calculationError = null;
                        });
                      },
                      validator: (value) =>
                          value == null ? 'Select a fee rule' : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _amountController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Transaction amount',
                        border: OutlineInputBorder(),
                      ),
                      validator: _validateAmount,
                      onChanged: (_) {
                        setState(() {
                          _calculatedFee = null;
                          _calculationError = null;
                        });
                      },
                    ),
                    const SizedBox(height: 24),
                    FilledButton.icon(
                      onPressed: _isCalculating || rules.isEmpty
                          ? null
                          : _calculate,
                      icon: const Icon(Icons.calculate),
                      label: Text(
                        _isCalculating ? 'Calculating...' : 'Calculate fee',
                      ),
                    ),
                  ],
                ),
              ),
              if (_calculationError != null) ...[
                const SizedBox(height: 16),
                Card(
                  color: Theme.of(context).colorScheme.errorContainer,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(_calculationError!),
                  ),
                ),
              ],
              if (_calculatedFee != null) ...[
                const SizedBox(height: 20),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        const Text('Calculated fee'),
                        const SizedBox(height: 8),
                        Text(
                          _calculatedFee!,
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              if (!widget.controller.isLoading && rules.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(20),
                  child: Text(
                    'No active Lipa fee rules are available.',
                    textAlign: TextAlign.center,
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
