import 'package:flutter/material.dart';

import '../widgets/login_form.dart';
import '../widgets/oauth_buttons.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({
    required this.onLogin,
    this.onForgotPassword,
    this.onRegister,
    this.onGoogleSignIn,
    this.isLoading = false,
    this.errorMessage,
    this.googleSignInEnabled = false,
    super.key,
  });

  final Future<void> Function({
    required String phoneNumber,
    required String password,
  })
  onLogin;

  final VoidCallback? onForgotPassword;
  final VoidCallback? onRegister;
  final VoidCallback? onGoogleSignIn;
  final bool isLoading;
  final String? errorMessage;
  final bool googleSignInEnabled;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    width: 76,
                    height: 76,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: colors.primaryContainer,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: colors.shadow.withValues(alpha: 0.08),
                          blurRadius: 18,
                          offset: const Offset(0, 7),
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.account_balance_wallet_rounded,
                      size: 38,
                      color: colors.primary,
                    ),
                  ),
                  const SizedBox(height: 28),
                  Text(
                    'Karibu WAKALA SMART',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Ingia kwenye akaunti yako ili kuendelea.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 30),
                  LoginForm(
                    onSubmit: onLogin,
                    isLoading: isLoading,
                    errorMessage: errorMessage,
                    onForgotPassword: onForgotPassword,
                  ),
                  const SizedBox(height: 24),
                  OAuthButtons(
                    googleEnabled: googleSignInEnabled,
                    onGooglePressed: onGoogleSignIn,
                  ),
                  if (onRegister != null) ...[
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('Huna akaunti?'),
                        TextButton(
                          onPressed: onRegister,
                          child: const Text('Jisajili'),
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
