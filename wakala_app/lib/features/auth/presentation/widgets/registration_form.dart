import 'package:flutter/material.dart';

import 'password_field.dart';

class RegistrationForm extends StatefulWidget {
  const RegistrationForm({
    required this.onSubmit,
    this.isLoading = false,
    this.errorMessage,
    this.showEmail = true,
    this.showBusinessName = true,
    super.key,
  });

  final Future<void> Function({
    required String fullName,
    required String phoneNumber,
    required String password,
    required String accountType,
    String? email,
    String? businessName,
  })
  onSubmit;

  final bool isLoading;
  final String? errorMessage;
  final bool showEmail;
  final bool showBusinessName;

  @override
  State<RegistrationForm> createState() => _RegistrationFormState();
}

class _RegistrationFormState extends State<RegistrationForm> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _businessController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  String? _accountType;
  bool _submitting = false;
  bool _acceptedTerms = false;

  bool get _busy => widget.isLoading || _submitting;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _businessController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy || !_formKey.currentState!.validate()) return;

    if (_accountType == null) {
      _showMessage('Chagua aina ya akaunti.');
      return;
    }

    if (!_acceptedTerms) {
      _showMessage('Kubali masharti ili kuendelea.');
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() => _submitting = true);

    try {
      await widget.onSubmit(
        fullName: _nameController.text.trim(),
        phoneNumber: _phoneController.text.trim(),
        password: _passwordController.text,
        accountType: _accountType!,
        email: widget.showEmail ? _emptyToNull(_emailController.text) : null,
        businessName: widget.showBusinessName
            ? _emptyToNull(_businessController.text)
            : null,
      );
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  String? _emptyToNull(String value) {
    final text = value.trim();
    return text.isEmpty ? null : text;
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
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
            controller: _nameController,
            enabled: !_busy,
            textCapitalization: TextCapitalization.words,
            autofillHints: const [AutofillHints.name],
            decoration: const InputDecoration(
              labelText: 'Jina kamili',
              hintText: 'Ingiza jina lako kamili',
              prefixIcon: Icon(Icons.person_outline),
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Ingiza jina lako.';
              }
              if (value.trim().length < 3) {
                return 'Jina ni fupi sana.';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _phoneController,
            enabled: !_busy,
            keyboardType: TextInputType.phone,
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
          if (widget.showEmail) ...[
            const SizedBox(height: 16),
            TextFormField(
              controller: _emailController,
              enabled: !_busy,
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
              decoration: const InputDecoration(
                labelText: 'Barua pepe (hiari)',
                hintText: 'Ingiza barua pepe',
                prefixIcon: Icon(Icons.email_outlined),
              ),
              validator: (value) {
                if (value != null && value.trim().isNotEmpty) {
                  if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                      .hasMatch(value.trim())) {
                    return 'Barua pepe si sahihi.';
                  }
                }
                return null;
              },
            ),
          ],
          if (widget.showBusinessName) ...[
            const SizedBox(height: 16),
            TextFormField(
              controller: _businessController,
              enabled: !_busy,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Jina la biashara (hiari)',
                hintText: 'Ingiza jina la biashara',
                prefixIcon: Icon(Icons.store_outlined),
              ),
            ),
          ],
          const SizedBox(height: 20),
          Text(
            'Aina ya akaunti',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            initialValue: _accountType,
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.account_circle_outlined),
              hintText: 'Chagua aina ya akaunti',
            ),
            items: const [
              DropdownMenuItem(
                value: 'OWNER',
                child: Text('Mmiliki wa biashara'),
              ),
              DropdownMenuItem(value: 'AGENT', child: Text('Wakala')),
            ],
            onChanged: _busy
                ? null
                : (value) => setState(() => _accountType = value),
            validator: (value) =>
                value == null ? 'Chagua aina ya akaunti.' : null,
          ),
          const SizedBox(height: 20),
          PasswordField(
            controller: _passwordController,
            enabled: !_busy,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Tengeneza password.';
              }
              if (value.length < 8) {
                return 'Password iwe na angalau herufi 8.';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _confirmPasswordController,
            enabled: !_busy,
            obscureText: true,
            textInputAction: TextInputAction.done,
            decoration: const InputDecoration(
              labelText: 'Rudia password',
              prefixIcon: Icon(Icons.lock_reset_outlined),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Rudia password yako.';
              }
              if (value != _passwordController.text) {
                return 'Password hazifanani.';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          CheckboxListTile(
            value: _acceptedTerms,
            onChanged: _busy
                ? null
                : (value) {
                    setState(() => _acceptedTerms = value ?? false);
                  },
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            title: const Text('Ninakubali masharti ya matumizi.'),
          ),
          if (widget.errorMessage != null) ...[
            const SizedBox(height: 8),
            Text(
              widget.errorMessage!,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.error,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          const SizedBox(height: 16),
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
                  : const Text('Fungua akaunti'),
            ),
          ),
        ],
      ),
    );
  }
}
