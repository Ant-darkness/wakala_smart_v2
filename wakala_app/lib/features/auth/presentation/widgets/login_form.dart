import 'package:flutter/material.dart';

import 'password_field.dart';

class LoginForm extends StatefulWidget {
  const LoginForm({
    required this.onSubmit,
    this.isLoading = false,
    this.errorMessage,
    this.onForgotPassword,
    super.key,
  });

  final Future<void> Function({
    required String phoneNumber,
    required String password,
  })
  onSubmit;

  final bool isLoading;
  final String? errorMessage;
  final VoidCallback? onForgotPassword;

  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _submitting = false;

  bool get _busy => widget.isLoading || _submitting;

  @override
  void dispose() {
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy || !_formKey.currentState!.validate()) return;

    FocusScope.of(context).unfocus();

    setState(() => _submitting = true);

    try {
      await widget.onSubmit(
        phoneNumber: _phoneController.text.trim(),
        password: _passwordController.text,
      );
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

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            controller: _phoneController,
            enabled: !_busy,
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.telephoneNumber],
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
          const SizedBox(height: 18),
          PasswordField(
            controller: _passwordController,
            enabled: !_busy,
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => _submit(),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Ingiza password.';
              }
              return null;
            },
          ),
          if (widget.errorMessage != null) ...[
            const SizedBox(height: 14),
            Text(
              widget.errorMessage!,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.error,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          if (widget.onForgotPassword != null) ...[
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: _busy ? null : widget.onForgotPassword,
                child: const Text('Umesahau password?'),
              ),
            ),
          ],
          const SizedBox(height: 12),
          SizedBox(
            height: 54,
            child: FilledButton(
              onPressed: _busy ? null : _submit,
              child: _busy
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Ingia'),
            ),
          ),
        ],
      ),
    );
  }
}
