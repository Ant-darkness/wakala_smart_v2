import 'package:flutter/material.dart';

import 'app_button.dart';

class UniversalFilterSheet {
  UniversalFilterSheet._();

  static Future<T?> show<T>({
    required BuildContext context,
    required Widget child,
    required T Function() onApply,
    String title = 'Chuja taarifa',
    String applyLabel = 'Tumia filters',
    String clearLabel = 'Ondoa filters',
    VoidCallback? onClear,
    bool isScrollControlled = true,
  }) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: isScrollControlled,
      useSafeArea: true,
      showDragHandle: true,
      builder: (sheetContext) {
        return _UniversalFilterSheetContent<T>(
          title: title,
          onApply: onApply,
          onClear: onClear,
          applyLabel: applyLabel,
          clearLabel: clearLabel,
          child: child,
        );
      },
    );
  }
}

class _UniversalFilterSheetContent<T> extends StatelessWidget {
  const _UniversalFilterSheetContent({
    required this.title,
    required this.child,
    required this.onApply,
    required this.onClear,
    required this.applyLabel,
    required this.clearLabel,
  });

  final String title;
  final Widget child;
  final T Function() onApply;
  final VoidCallback? onClear;
  final String applyLabel;
  final String clearLabel;

  @override
  Widget build(BuildContext context) {
    return FractionallySizedBox(
      heightFactor: 0.88,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.w600),
                  ),
                ),
                IconButton(
                  tooltip: 'Funga',
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: child,
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.all(16),
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  if (onClear != null) ...[
                    Expanded(
                      child: AppButton(
                        label: clearLabel,
                        variant: AppButtonVariant.outlined,
                        onPressed: () {
                          onClear!();
                          Navigator.of(context).pop();
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: AppButton(
                      label: applyLabel,
                      onPressed: () {
                        Navigator.of(context).pop<T>(onApply());
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
