import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class SecurityTokenRevealPage extends StatefulWidget {
  const SecurityTokenRevealPage({
    super.key,
    required this.securityToken,
    this.onContinue,
  });

  final String securityToken;
  final VoidCallback? onContinue;

  @override
  State<SecurityTokenRevealPage> createState() =>
      _SecurityTokenRevealPageState();
}

class _SecurityTokenRevealPageState extends State<SecurityTokenRevealPage> {
  bool _isVisible = false;
  bool _hasCopied = false;

  Future<void> _copyToken() async {
    final token = widget.securityToken.trim();

    if (token.isEmpty) return;

    await Clipboard.setData(ClipboardData(text: token));

    if (!mounted) return;

    setState(() => _hasCopied = true);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Security token imenakiliwa.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final hasToken = widget.securityToken.trim().isNotEmpty;

    return Scaffold(
      appBar: AppBar(title: const Text('Security token'), centerTitle: false),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 76,
                  height: 76,
                  decoration: BoxDecoration(
                    color: colors.primaryContainer,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: colors.shadow.withValues(alpha: 0.08),
                        blurRadius: 18,
                        offset: const Offset(4, 6),
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.shield_outlined,
                    size: 38,
                    color: colors.onPrimaryContainer,
                  ),
                ),
              ),
              const SizedBox(height: 28),
              Text(
                'Hifadhi security token yako',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Token hii ni taarifa ya siri. Ihifadhi sehemu '
                'salama na usimshirikishe mtu mwingine.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 24),
              if (!hasToken)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: colors.errorContainer,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    'Hakuna security token iliyopokelewa. '
                    'Tafadhali wasiliana na mfumo ili kuipata.',
                    style: TextStyle(color: colors.onErrorContainer),
                  ),
                )
              else ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: colors.surfaceContainerHighest.withValues(
                      alpha: 0.55,
                    ),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: colors.outlineVariant.withValues(alpha: 0.5),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            'SECURITY TOKEN',
                            style: theme.textTheme.labelSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.1,
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                          const Spacer(),
                          IconButton(
                            tooltip: _isVisible
                                ? 'Ficha token'
                                : 'Onyesha token',
                            onPressed: () {
                              setState(() {
                                _isVisible = !_isVisible;
                              });
                            },
                            icon: Icon(
                              _isVisible
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SelectableText(
                        _isVisible
                            ? widget.securityToken
                            : '••••••••••••••••••••',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(height: 16),
                      OutlinedButton.icon(
                        onPressed: _copyToken,
                        icon: Icon(
                          _hasCopied
                              ? Icons.check_circle_outline
                              : Icons.copy_rounded,
                        ),
                        label: Text(
                          _hasCopied ? 'Imenakiliwa' : 'Nakili token',
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: colors.tertiaryContainer.withValues(alpha: 0.65),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.warning_amber_rounded,
                        color: colors.onTertiaryContainer,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Usiweke token kwenye picha, ujumbe wa '
                          'kawaida au sehemu isiyo salama.',
                          style: TextStyle(
                            color: colors.onTertiaryContainer,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 28),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: hasToken ? widget.onContinue : null,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text('Nimeelewa, endelea'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
