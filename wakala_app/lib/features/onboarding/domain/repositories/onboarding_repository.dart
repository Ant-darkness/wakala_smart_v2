import '../entities/onboarding_profile.dart';

abstract interface class OnboardingRepository {
  /// Returns null when the user has not created an onboarding profile yet.
  Future<OnboardingProfile?> getProfile();

  /// Saves the supplied profile fields and returns the server response.
  Future<OnboardingProfile> saveProfile(Map<String, dynamic> profileData);
}
