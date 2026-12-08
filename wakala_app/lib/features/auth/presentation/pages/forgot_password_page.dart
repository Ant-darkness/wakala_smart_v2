import 'package:flutter/material.dart';

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({
    required this.onSubmit,
    this.isLoading = false,
    this.errorMessage,
    this.onBackToLogin,
    super.key,
  });

  final Future<void> Function(String phoneNumber) onSubmit;
  final bool isLoading;
  final String? errorMessage;
  final VoidCallback? onBackToLogin;

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  bool _submitting = false;
  bool _submitted = false;

  bool get _busy => widget.isLoading || _submitting;

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy || !_formKey.currentState!.validate()) return;

    setState(() => _submitting = true);
    FocusScope.of(context).unfocus();

    try {
      await widget.onSubmit(_phoneController.text.trim());

      if (mounted) {
        setState(() => _submitted = true);
      }
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Umesahau password?')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Icon(
                    _submitted
                        ? Icons.mark_email_read_outlined
                        : Icons.lock_reset_rounded,
                    size: 64,
                    color: colors.primary,
                  ),
                  const SizedBox(height: 22),
                  Text(
                    _submitted ? 'Ombi limepokelewa' : 'Rejesha password yako',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    _submitted
                        ? 'Ikiwa namba yako imesajiliwa, utapokea maelekezo ya kurejesha password.'
                        : 'Ingiza namba ya simu iliyotumika kusajili akaunti.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 28),
                  if (!_submitted)
                    Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          TextFormField(
                            controller: _phoneController,
                            enabled: !_busy,
                            keyboardType: TextInputType.phone,
                            decoration: const InputDecoration(
                              labelText: 'Namba ya simu',
                              hintText: 'Ingiza namba ya simu',
                              prefixIcon: Icon(Icons.phone_outlined),
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Ingiza namba ya simu.';
                              }
                              return null;
                            },
                          ),
                          if (widget.errorMessage != null) ...[
                            const SizedBox(height: 12),
                            Text(
                              widget.errorMessage!,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colors.error,
                              ),
                            ),
                          ],
                          const SizedBox(height: 22),
                          SizedBox(
                            width: double.infinity,
                            height: 52,
                            child: FilledButton(
                              onPressed: _busy ? null : _submit,
                              child: _busy
                                  ? const SizedBox(
                                      height: 21,
                                      width: 21,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Text('Tuma ombi'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (_submitted)
                    SizedBox(
                      height: 52,
                      child: FilledButton(
                        onPressed: widget.onBackToLogin,
                        child: const Text('Rudi kuingia'),
                      ),
                    ),
                  if (!_submitted && widget.onBackToLogin != null)
                    TextButton(
                      onPressed: _busy ? null : widget.onBackToLogin,
                      child: const Text('Rudi kuingia'),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
