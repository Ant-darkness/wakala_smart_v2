import '../../domain/entities/onboarding_profile.dart';

class ProfileSetupModel extends OnboardingProfile {
  ProfileSetupModel({
    required super.data,
    required super.isComplete,
    super.completedAt,
  });

  factory ProfileSetupModel.fromJson(Map<String, dynamic> json) {
    final profileJson = _readProfileData(json);

    return ProfileSetupModel(
      data: profileJson,
      isComplete: _readBool(json, const [
        'is_complete',
        'isComplete',
        'onboarding_complete',
        'onboardingCompleted',
      ]),
      completedAt: _readDateTime(json, const [
        'completed_at',
        'completedAt',
        'onboarding_completed_at',
      ]),
    );
  }

  factory ProfileSetupModel.fromEntity(OnboardingProfile profile) {
    return ProfileSetupModel(
      data: profile.data,
      isComplete: profile.isComplete,
      completedAt: profile.completedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'profile_data': Map<String, dynamic>.from(data),
      'is_complete': isComplete,
      if (completedAt != null)
        'completed_at': completedAt!.toUtc().toIso8601String(),
    };
  }

  static Map<String, dynamic> _readProfileData(Map<String, dynamic> json) {
    for (final key in const ['profile_data', 'profileData', 'profile']) {
      final value = json[key];

      if (value is Map) {
        return Map<String, dynamic>.from(value);
      }
    }

    // Some APIs return profile fields directly in the response object.
    const metadataKeys = {
      'is_complete',
      'isComplete',
      'onboarding_complete',
      'onboardingCompleted',
      'completed_at',
      'completedAt',
      'onboarding_completed_at',
    };

    return Map<String, dynamic>.fromEntries(
      json.entries.where((entry) => !metadataKeys.contains(entry.key)),
    );
  }

  static bool _readBool(Map<String, dynamic> json, List<String> keys) {
    for (final key in keys) {
      final value = json[key];

      if (value is bool) return value;

      if (value is num) return value != 0;

      if (value is String) {
        switch (value.trim().toLowerCase()) {
          case 'true':
          case '1':
          case 'yes':
          case 'completed':
            return true;
          case 'false':
          case '0':
          case 'no':
          case 'incomplete':
            return false;
        }
      }
    }

    return false;
  }

  static DateTime? _readDateTime(Map<String, dynamic> json, List<String> keys) {
    for (final key in keys) {
      final value = json[key];

      if (value is DateTime) return value.toLocal();

      if (value is String && value.trim().isNotEmpty) {
        final parsed = DateTime.tryParse(value);
        if (parsed != null) return parsed.toLocal();
      }

      if (value is int) {
        final milliseconds = value.abs() < 100000000000 ? value * 1000 : value;

        return DateTime.fromMillisecondsSinceEpoch(
          milliseconds,
          isUtc: true,
        ).toLocal();
      }
    }

    return null;
  }
}
