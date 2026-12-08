import 'package:flutter/foundation.dart';

import '../domain/entities/onboarding_profile.dart';
import '../domain/repositories/onboarding_repository.dart';

enum OnboardingStatus { initial, loading, ready, saving, success, failure }

class OnboardingController extends ChangeNotifier {
  OnboardingController({required this._repository});

  final OnboardingRepository _repository;

  OnboardingStatus _status = OnboardingStatus.initial;
  OnboardingProfile? _profile;
  String? _errorMessage;
  bool _disposed = false;

  OnboardingStatus get status => _status;
  OnboardingProfile? get profile => _profile;
  String? get errorMessage => _errorMessage;

  bool get isLoading => _status == OnboardingStatus.loading;
  bool get isSaving => _status == OnboardingStatus.saving;
  bool get hasError => _errorMessage != null;

  Future<void> loadProfile() async {
    _setStatus(OnboardingStatus.loading);
    _errorMessage = null;
    _notify();

    try {
      _profile = await _repository.getProfile();
      _setStatus(OnboardingStatus.ready);
    } catch (error) {
      _errorMessage = _messageFrom(error);
      _setStatus(OnboardingStatus.failure);
    }

    _notify();
  }

  Future<bool> saveProfile(Map<String, dynamic> profileData) async {
    if (profileData.isEmpty) {
      _errorMessage = 'Tafadhali jaza taarifa zinazohitajika.';
      _setStatus(OnboardingStatus.failure);
      _notify();
      return false;
    }

    _errorMessage = null;
    _setStatus(OnboardingStatus.saving);
    _notify();

    try {
      _profile = await _repository.saveProfile(profileData);
      _setStatus(OnboardingStatus.success);
      _notify();
      return true;
    } catch (error) {
      _errorMessage = _messageFrom(error);
      _setStatus(OnboardingStatus.failure);
      _notify();
      return false;
    }
  }

  void clearError() {
    if (_errorMessage == null) return;

    _errorMessage = null;

    if (_status == OnboardingStatus.failure) {
      _setStatus(
        _profile == null ? OnboardingStatus.initial : OnboardingStatus.ready,
      );
    }

    _notify();
  }

  void resetSuccessState() {
    if (_status != OnboardingStatus.success) return;

    _setStatus(OnboardingStatus.ready);
    _notify();
  }

  String _messageFrom(Object error) {
    final message = error.toString().trim();

    if (message.isEmpty) {
      return 'Imeshindikana kuhifadhi taarifa. Jaribu tena.';
    }

    return message.startsWith('Exception: ')
        ? message.substring('Exception: '.length)
        : message;
  }

  void _setStatus(OnboardingStatus value) {
    _status = value;
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
