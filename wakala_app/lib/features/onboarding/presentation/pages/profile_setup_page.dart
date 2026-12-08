import 'package:flutter/material.dart';

import '../../application/onboarding_controller.dart';

class OnboardingField {
  const OnboardingField({
    required this.keyName,
    required this.label,
    this.hint,
    this.initialValue,
    this.required = true,
    this.keyboardType = TextInputType.text,
    this.maxLines = 1,
  });

  final String keyName;
  final String label;
  final String? hint;
  final String? initialValue;
  final bool required;
  final TextInputType keyboardType;
  final int maxLines;
}

class ProfileSetupPage extends StatefulWidget {
  const ProfileSetupPage({
    super.key,
    required this.controller,
    required this.fields,
    this.title = 'Kamilisha wasifu wako',
    this.description = 'Jaza taarifa zinazohitajika ili kuendelea.',
    this.onCompleted,
  });

  final OnboardingController controller;
  final List<OnboardingField> fields;
  final String title;
  final String description;
  final VoidCallback? onCompleted;

  @override
  State<ProfileSetupPage> createState() => _ProfileSetupPageState();
}

class _ProfileSetupPageState extends State<ProfileSetupPage> {
  final _formKey = GlobalKey<FormState>();
  final Map<String, TextEditingController> _fieldControllers = {};
  bool _profileApplied = false;

  @override
  void initState() {
    super.initState();

    for (final field in widget.fields) {
      _fieldControllers[field.keyName] = TextEditingController(
        text: field.initialValue ?? '',
      );
    }

    widget.controller.addListener(_handleControllerChanged);

    if (widget.controller.profile != null) {
      _applyExistingProfile();
    } else {
      widget.controller.loadProfile();
    }
  }

  @override
  void didUpdateWidget(covariant ProfileSetupPage oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_handleControllerChanged);
      widget.controller.addListener(_handleControllerChanged);
      _profileApplied = false;
      widget.controller.loadProfile();
    }
  }

  void _handleControllerChanged() {
    if (!mounted) return;

    if (!_profileApplied && widget.controller.profile != null) {
      _applyExistingProfile();
    }

    setState(() {});
  }

  void _applyExistingProfile() {
    final data = widget.controller.profile?.data;
    if (data == null) return;

    for (final field in widget.fields) {
      final value = data[field.keyName];

      if (value != null) {
        _fieldControllers[field.keyName]?.text = value.toString();
      }
    }

    _profileApplied = true;
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) return;

    final profileData = <String, dynamic>{};

    for (final field in widget.fields) {
      final value = _fieldControllers[field.keyName]?.text.trim() ?? '';

      if (value.isNotEmpty) {
        profileData[field.keyName] = value;
      }
    }

    final saved = await widget.controller.saveProfile(profileData);

    if (!mounted) return;

    if (saved) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Taarifa zako zimehifadhiwa kikamilifu.'),
          behavior: SnackBarBehavior.floating,
        ),
      );

      widget.controller.resetSuccessState();
      widget.onCompleted?.call();
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_handleControllerChanged);

    for (final controller in _fieldControllers.values) {
      controller.dispose();
    }

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final controller = widget.controller;

    if (controller.isLoading && controller.profile == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Mipangilio ya mwanzo')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (controller.status == OnboardingStatus.failure &&
        controller.profile == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Mipangilio ya mwanzo')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.cloud_off_outlined, size: 44),
                const SizedBox(height: 12),
                Text(
                  controller.errorMessage ?? 'Imeshindikana kupata taarifa.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: controller.loadProfile,
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('Jaribu tena'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mipangilio ya mwanzo'),
        centerTitle: false,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: colors.primaryContainer,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [
                      BoxShadow(
                        color: colors.shadow.withValues(alpha: 0.08),
                        blurRadius: 14,
                        offset: const Offset(4, 5),
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.person_outline_rounded,
                    color: colors.onPrimaryContainer,
                    size: 28,
                  ),
                ),
                const SizedBox(height: 22),
                Text(
                  widget.title,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  widget.description,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 28),
                ...widget.fields.map(_buildField),
                if (controller.errorMessage != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: colors.errorContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      controller.errorMessage!,
                      style: TextStyle(color: colors.onErrorContainer),
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: controller.isSaving ? null : _submit,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: controller.isSaving
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Hifadhi na endelea'),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildField(OnboardingField field) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            field.label,
            style: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: _fieldControllers[field.keyName],
            keyboardType: field.keyboardType,
            maxLines: field.maxLines,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
              hintText: field.hint,
              filled: true,
              fillColor: colors.surfaceContainerHighest.withValues(alpha: 0.45),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(
                  color: colors.outlineVariant.withValues(alpha: 0.45),
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: colors.primary, width: 1.5),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 15,
              ),
            ),
            validator: (value) {
              if (field.required && (value == null || value.trim().isEmpty)) {
                return 'Tafadhali jaza ${field.label.toLowerCase()}.';
              }

              return null;
            },
          ),
        ],
      ),
    );
  }
}
