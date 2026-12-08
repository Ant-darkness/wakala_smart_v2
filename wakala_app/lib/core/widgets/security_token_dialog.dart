import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_button.dart';

class SecurityTokenDialog {
  SecurityTokenDialog._();

  static Future<void> show({
    required BuildContext context,
    required String token,
    String title = 'Security Token',
    String warning = 'Hifadhi token hii sehemu salama. Usimpe mtu mwingine.',
  }) {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return _SecurityTokenDialogContent(
          token: token,
          title: title,
          warning: warning,
        );
      },
    );
  }
}

class _SecurityTokenDialogContent extends StatefulWidget {
  const _SecurityTokenDialogContent({
    required this.token,
    required this.title,
    required this.warning,
  });

  final String token;
  final String title;
  final String warning;

  @override
  State<_SecurityTokenDialogContent> createState() =>
      _SecurityTokenDialogContentState();
}

class _SecurityTokenDialogContentState
    extends State<_SecurityTokenDialogContent> {
  bool _isVisible = false;

  Future<void> _copyToken() async {
    await Clipboard.setData(ClipboardData(text: widget.token));

    if (!mounted) return;

    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Token imenakiliwa.')));
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return AlertDialog(
      icon: Icon(Icons.shield_outlined, size: 36, color: colors.primary),
      title: Text(widget.title),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(widget.warning),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: colors.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                Expanded(
                  child: SelectableText(
                    _isVisible ? widget.token : '••••••••••••••••',
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: _isVisible ? 'Ficha token' : 'Onyesha token',
                  onPressed: () {
                    setState(() => _isVisible = !_isVisible);
                  },
                  icon: Icon(
                    _isVisible
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Hakikisha umeihifadhi kabla ya kufunga dirisha hili.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
      actions: [
        AppButton(
          label: 'Nakili token',
          variant: AppButtonVariant.outlined,
          icon: Icons.copy,
          onPressed: _copyToken,
        ),
        AppButton(
          label: 'Nimeihifadhi',
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}
