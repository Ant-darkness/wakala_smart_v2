import 'package:flutter/material.dart';

import '../../domain/entities/smart_threshold_setting.dart';

class SmartThresholdPage extends StatelessWidget {
  const SmartThresholdPage({
    required this.thresholds,
    required this.itemBuilder,
    required this.onSave,
    this.isLoading = false,
    this.errorMessage,
    super.key,
  });

  final List<SmartThresholdSetting> thresholds;

  final Widget Function(BuildContext context, SmartThresholdSetting setting)
  itemBuilder;

  final Future<bool> Function(SmartThresholdSetting setting) onSave;
  final bool isLoading;
  final String? errorMessage;

  Future<void> _save(
    BuildContext context,
    SmartThresholdSetting setting,
  ) async {
    try {
      final success = await onSave(setting);

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            success
                ? 'Threshold imehifadhiwa.'
                : 'Threshold haikuweza kuhifadhiwa.',
          ),
        ),
      );
    } catch (error) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Hitilafu ya kuhifadhi: $error')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Smart Thresholds')),
      body: Builder(
        builder: (context) {
          if (isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (errorMessage != null && thresholds.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline, size: 42),
                    const SizedBox(height: 12),
                    Text(errorMessage!, textAlign: TextAlign.center),
                  ],
                ),
              ),
            );
          }

          if (thresholds.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.tune_outlined, size: 42),
                    SizedBox(height: 12),
                    Text(
                      'Hakuna Smart Threshold zilizopatikana.',
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: thresholds.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final setting = thresholds[index];

              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      itemBuilder(context, setting),
                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton.icon(
                          onPressed: () => _save(context, setting),
                          icon: const Icon(Icons.save_outlined),
                          label: const Text('Hifadhi'),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
