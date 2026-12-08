import 'package:flutter/material.dart';

import '../../domain/entities/daily_register.dart';

class DailyClosingPage extends StatefulWidget {
  const DailyClosingPage({
    required this.register,
    required this.onClose,
    this.expectedCash,
    this.countedCash,
    this.variance,
    this.isClosing = false,
    super.key,
  });

  final DailyRegister? register;
  final String? expectedCash;
  final String? countedCash;
  final String? variance;
  final bool isClosing;

  final Future<bool> Function({required String actualCash, String? notes})
  onClose;

  @override
  State<DailyClosingPage> createState() => _DailyClosingPageState();
}

class _DailyClosingPageState extends State<DailyClosingPage> {
  late final TextEditingController _cashController;
  late final TextEditingController _notesController;

  final _formKey = GlobalKey<FormState>();

  static final RegExp _amountPattern = RegExp(r'^\d+(\.\d{1,2})?$');

  @override
  void initState() {
    super.initState();
    _cashController = TextEditingController(text: widget.countedCash ?? '');
    _notesController = TextEditingController();
  }

  @override
  void didUpdateWidget(covariant DailyClosingPage oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.countedCash != widget.countedCash &&
        widget.countedCash != _cashController.text) {
      _cashController.text = widget.countedCash ?? '';
    }
  }

  @override
  void dispose() {
    _cashController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  bool get _isOpen {
    return widget.register?.status.name.toUpperCase() == 'OPEN';
  }

  String _formatRegisterDate(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    if (widget.expectedCash == null || widget.expectedCash!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Expected Cash haijapatikana kutoka kwenye reconciliation ya mfumo.',
          ),
        ),
      );
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Thibitisha Daily Closing'),
        content: const Text(
          'Hakikisha umehesabu fedha halisi kabla ya kufunga register.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Ghairi'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Endelea'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    try {
      final success = await widget.onClose(
        actualCash: _cashController.text.trim(),
        notes: _notesController.text.trim().isEmpty
            ? null
            : _notesController.text.trim(),
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            success
                ? 'Ombi la kufunga register limewasilishwa.'
                : 'Register haikuweza kufungwa.',
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Hitilafu: $error')));
    }
  }

  Widget _balanceRow({
    required String label,
    required String? value,
    IconData? icon,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          if (icon != null) ...[
            Icon(icon, size: 20),
            const SizedBox(width: 10),
          ],
          Expanded(child: Text(label)),
          Text(
            value == null || value.isEmpty ? 'Inasubiri' : value,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final register = widget.register;

    return Scaffold(
      appBar: AppBar(title: const Text('Daily Closing')),
      body: register == null
          ? const Center(child: Text('Hakuna Daily Register ya kuonyesha.'))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Taarifa za Register',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 12),
                        _balanceRow(
                          label: 'Tarehe',
                          value: _formatRegisterDate(register.registerDate),
                          icon: Icons.calendar_today_outlined,
                        ),
                        _balanceRow(
                          label: 'Hali',
                          value: register.status.name.toUpperCase(),
                          icon: Icons.info_outline,
                        ),
                        _balanceRow(
                          label: 'Opening Balance',
                          value: register.openingBalance,
                          icon: Icons.account_balance_wallet_outlined,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Reconciliation',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        _balanceRow(
                          label: 'Expected Cash — mfumo',
                          value: widget.expectedCash,
                          icon: Icons.calculate_outlined,
                        ),
                        const Divider(),
                        _balanceRow(
                          label: 'Variance — mfumo',
                          value: widget.variance,
                          icon: Icons.compare_arrows,
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Expected Cash huhesabiwa kutoka kwenye miamala '
                          'na movements zinazohusika. Wakala haingizi '
                          'tena miamala wala float hapa.',
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                if (_isOpen)
                  Form(
                    key: _formKey,
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Hesabu ya Fedha Halisi',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Hesabu fedha zilizopo mkononi kisha ingiza '
                              'jumla yake hapa.',
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _cashController,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                              decoration: const InputDecoration(
                                labelText: 'Actual Cash',
                                hintText: '0.00',
                                prefixIcon: Icon(Icons.payments_outlined),
                                border: OutlineInputBorder(),
                              ),
                              validator: (value) {
                                final input = value?.trim() ?? '';

                                if (input.isEmpty) {
                                  return 'Ingiza fedha ulizohesabu.';
                                }

                                if (!_amountPattern.hasMatch(input)) {
                                  return 'Tumia kiasi sahihi, mfano 15000 au 15000.50.';
                                }

                                return null;
                              },
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _notesController,
                              maxLines: 3,
                              decoration: const InputDecoration(
                                labelText: 'Maelezo (si lazima)',
                                border: OutlineInputBorder(),
                                alignLabelWithHint: true,
                              ),
                            ),
                            const SizedBox(height: 20),
                            SizedBox(
                              width: double.infinity,
                              child: FilledButton.icon(
                                onPressed: widget.isClosing ? null : _submit,
                                icon: widget.isClosing
                                    ? const SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : const Icon(Icons.lock_clock_outlined),
                                label: Text(
                                  widget.isClosing
                                      ? 'Inafunga...'
                                      : 'Funga Daily Register',
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                else
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Text(
                        'Register hii haiko OPEN. Hakuna closing action '
                        'inayopatikana kwa sasa.',
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}
