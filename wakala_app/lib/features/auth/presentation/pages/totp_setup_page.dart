import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../data/models/totp_setup_model.dart';

class TotpSetupPage extends StatefulWidget {
  const TotpSetupPage({
    required this.setup,
    required this.onVerify,
    this.isLoading = false,
    this.errorMessage,
    super.key,
  });

  final TotpSetupModel setup;
  final Future<bool> Function(String code) onVerify;
  final bool isLoading;
  final String? errorMessage;

  @override
  State<TotpSetupPage> createState() => _TotpSetupPageState();
}

class _TotpSetupPageState extends State<TotpSetupPage> {
  final _codeController = TextEditingController();
  bool _submitting = false;
  bool _showSecret = false;

  bool get _busy => widget.isLoading || _submitting;

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _copySecret() async {
    await Clipboard.setData(ClipboardData(text: widget.setup.secret));

    if (!mounted) return;

    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Secret key imenakiliwa.')));
  }

  Future<void> _verify() async {
    final code = _codeController.text.trim();

    if (!RegExp(r'^\d{6}$').hasMatch(code)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ingiza code yenye tarakimu 6.')),
      );
      return;
    }

    if (_busy) return;

    FocusScope.of(context).unfocus();
    setState(() => _submitting = true);

    try {
      final verified = await widget.onVerify(code);

      if (!mounted) return;

      if (verified) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('TOTP imethibitishwa kikamilifu.')),
        );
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
      appBar: AppBar(title: const Text('Usalama wa akaunti')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(22),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Icon(Icons.security_rounded, size: 64, color: colors.primary),
                  const SizedBox(height: 18),
                  Text(
                    'Washa uthibitishaji wa hatua mbili',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Tumia programu inayotengeneza OTP kuongeza '
                    'usalama wa akaunti yako.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 26),
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: colors.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: colors.outlineVariant),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Secret key',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 12),
                        SelectableText(
                          _showSecret
                              ? widget.setup.secret
                              : '••••••••••••••••',
                          style: theme.textTheme.bodyLarge?.copyWith(
                            letterSpacing: 1.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            TextButton.icon(
                              onPressed: () {
                                setState(() => _showSecret = !_showSecret);
                              },
                              icon: Icon(
                                _showSecret
                                    ? Icons.visibility_off
                                    : Icons.visibility,
                              ),
                              label: Text(_showSecret ? 'Ficha' : 'Onyesha'),
                            ),
                            const Spacer(),
                            IconButton(
                              tooltip: 'Nakili secret key',
                              onPressed: _copySecret,
                              icon: const Icon(Icons.copy_rounded),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Hatua za kufuata',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    '1. Fungua programu yako ya authenticator.\n'
                    '2. Ongeza akaunti mpya.\n'
                    '3. Ingiza secret key iliyoonyeshwa hapo juu.\n'
                    '4. Ingiza code ya tarakimu 6 hapa chini.',
                  ),
                  const SizedBox(height: 22),
                  TextFormField(
                    controller: _codeController,
                    enabled: !_busy,
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.center,
                    maxLength: 6,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(6),
                    ],
                    decoration: const InputDecoration(
                      labelText: 'OTP code',
                      hintText: '000000',
                      counterText: '',
                      prefixIcon: Icon(Icons.password_rounded),
                    ),
                  ),
                  if (widget.errorMessage != null) ...[
                    const SizedBox(height: 10),
                    Text(
                      widget.errorMessage!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.error,
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 52,
                    child: FilledButton(
                      onPressed: _busy ? null : _verify,
                      child: _busy
                          ? const SizedBox(
                              height: 21,
                              width: 21,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Thibitisha na kuwasha TOTP'),
                    ),
                  ),
                  if (widget.setup.recoveryCodes.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    Text(
                      'Recovery codes',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Hifadhi codes hizi mahali salama. '
                      'Zitumie tu pale unaposhindwa kutumia authenticator.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ...widget.setup.recoveryCodes.map(
                      (code) => ListTile(
                        dense: true,
                        leading: const Icon(Icons.key_rounded),
                        title: SelectableText(code),
                      ),
                    ),
                    OutlinedButton.icon(
                      onPressed: () async {
                        await Clipboard.setData(
                          ClipboardData(
                            text: widget.setup.recoveryCodes.join('\n'),
                          ),
                        );

                        if (!context.mounted) return;

                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Recovery codes zimenakiliwa.'),
                          ),
                        );
                      },
                      icon: const Icon(Icons.copy_all_rounded),
                      label: const Text('Nakili recovery codes'),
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
