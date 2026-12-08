import 'package:flutter/material.dart';

enum AppButtonVariant { primary, secondary, outlined, text, danger }

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.isLoading = false,
    this.enabled = true,
    this.icon,
    this.width,
    this.height = 48,
    this.borderRadius = 12,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final bool isLoading;
  final bool enabled;
  final IconData? icon;
  final double? width;
  final double height;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isEnabled = enabled && !isLoading && onPressed != null;

    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(borderRadius),
    );

    final child = SizedBox(
      width: width,
      height: height,
      child: _buildButton(
        context: context,
        colors: colors,
        shape: shape,
        isEnabled: isEnabled,
      ),
    );

    return child;
  }

  Widget _buildButton({
    required BuildContext context,
    required ColorScheme colors,
    required OutlinedBorder shape,
    required bool isEnabled,
  }) {
    final content = _buildContent(context);

    switch (variant) {
      case AppButtonVariant.primary:
        return FilledButton(
          onPressed: isEnabled ? onPressed : null,
          style: FilledButton.styleFrom(shape: shape),
          child: content,
        );

      case AppButtonVariant.secondary:
        return FilledButton.tonal(
          onPressed: isEnabled ? onPressed : null,
          style: FilledButton.styleFrom(shape: shape),
          child: content,
        );

      case AppButtonVariant.outlined:
        return OutlinedButton(
          onPressed: isEnabled ? onPressed : null,
          style: OutlinedButton.styleFrom(shape: shape),
          child: content,
        );

      case AppButtonVariant.text:
        return TextButton(
          onPressed: isEnabled ? onPressed : null,
          style: TextButton.styleFrom(shape: shape),
          child: content,
        );

      case AppButtonVariant.danger:
        return FilledButton(
          onPressed: isEnabled ? onPressed : null,
          style: FilledButton.styleFrom(
            backgroundColor: colors.error,
            foregroundColor: colors.onError,
            disabledBackgroundColor: colors.error.withValues(alpha: 0.35),
            shape: shape,
          ),
          child: content,
        );
    }
  }

  Widget _buildContent(BuildContext context) {
    if (isLoading) {
      return const SizedBox(
        width: 20,
        height: 20,
        child: CircularProgressIndicator(strokeWidth: 2),
      );
    }

    if (icon == null) {
      return Text(label);
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [Icon(icon, size: 18), const SizedBox(width: 8), Text(label)],
    );
  }
}
