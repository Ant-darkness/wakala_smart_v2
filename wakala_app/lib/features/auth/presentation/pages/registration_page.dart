import 'package:flutter/material.dart';

import '../widgets/registration_form.dart';

class RegistrationPage extends StatelessWidget {
  const RegistrationPage({
    required this.onRegister,
    this.onLogin,
    this.isLoading = false,
    this.errorMessage,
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
  onRegister;

  final VoidCallback? onLogin;
  final bool isLoading;
  final String? errorMessage;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Usajili')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(22),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Fungua akaunti yako',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Jaza taarifa zako ili kuanza kutumia WAKALA SMART.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 26),
                  RegistrationForm(
                    onSubmit: onRegister,
                    isLoading: isLoading,
                    errorMessage: errorMessage,
                  ),
                  if (onLogin != null) ...[
                    const SizedBox(height: 18),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('Tayari una akaunti?'),
                        TextButton(
                          onPressed: onLogin,
                          child: const Text('Ingia'),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
