import '../../domain/entities/onboarding_profile.dart';
import '../../domain/repositories/onboarding_repository.dart';
import '../datasources/onboarding_remote_datasource.dart';

class OnboardingRepositoryImpl implements OnboardingRepository {
  OnboardingRepositoryImpl({required this._remoteDatasource});

  final OnboardingRemoteDatasource _remoteDatasource;

  @override
  Future<OnboardingProfile?> getProfile() {
    return _remoteDatasource.getProfile();
  }

  @override
  Future<OnboardingProfile> saveProfile(Map<String, dynamic> profileData) {
    return _remoteDatasource.saveProfile(profileData);
  }
}
