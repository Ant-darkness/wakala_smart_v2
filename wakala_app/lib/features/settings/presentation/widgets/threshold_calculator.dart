import 'package:flutter/material.dart';

class ThresholdCalculator extends StatefulWidget {
  const ThresholdCalculator({
    required this.label,
    required this.initialValue,
    required this.onChanged,
    this.description,
    this.unitLabel,
    this.enabled = true,
    this.decimalPlaces = 2,
    super.key,
  });

  final String label;
  final String initialValue;
  final String? description;
  final String? unitLabel;
  final ValueChanged<String> onChanged;
  final bool enabled;
  final int decimalPlaces;

  @override
  State<ThresholdCalculator> createState() => _ThresholdCalculatorState();
}

class _ThresholdCalculatorState extends State<ThresholdCalculator> {
  late final TextEditingController _controller;
  String? _errorMessage;

  RegExp get _amountPattern {
    if (widget.decimalPlaces == 0) {
      return RegExp(r'^\d+$');
    }

    return RegExp('^\\\\d+(\\\\.\\\\d{1,${widget.decimalPlaces}})?\$');
  }

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue);
  }

  @override
  void didUpdateWidget(covariant ThresholdCalculator oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.initialValue != widget.initialValue &&
        widget.initialValue != _controller.text) {
      _controller.text = widget.initialValue;
      _errorMessage = null;
    }
  }

  void _handleChanged(String value) {
    final normalized = value.trim();

    if (normalized.isEmpty) {
      setState(() => _errorMessage = null);
      return;
    }

    if (!_amountPattern.hasMatch(normalized)) {
      setState(() {
        _errorMessage = widget.decimalPlaces == 0
            ? 'Ingiza namba kamili isiyo hasi.'
            : 'Ingiza kiasi sahihi chenye hadi '
                  '${widget.decimalPlaces} decimal places.';
      });
      return;
    }

    setState(() => _errorMessage = null);
    widget.onChanged(normalized);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        if (widget.description != null) ...[
          const SizedBox(height: 4),
          Text(
            widget.description!,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
        const SizedBox(height: 10),
        TextFormField(
          controller: _controller,
          enabled: widget.enabled,
          keyboardType: TextInputType.numberWithOptions(
            decimal: widget.decimalPlaces > 0,
          ),
          decoration: InputDecoration(
            hintText: widget.decimalPlaces == 0 ? '0' : '0.00',
            suffixText: widget.unitLabel,
            prefixIcon: const Icon(Icons.tune_outlined),
            errorText: _errorMessage,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
          ),
          onChanged: _handleChanged,
        ),
      ],
    );
  }
}
