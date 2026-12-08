import 'package:flutter/foundation.dart';

import '../domain/entities/user_profile.dart';
import '../domain/repositories/profile_repository.dart';

class ProfileController extends ChangeNotifier {
  ProfileController({required this._profileRepository});

  final ProfileRepository _profileRepository;

  UserProfile? _profile;
  bool _isLoading = false;
  String? _errorMessage;
  bool _disposed = false;

  UserProfile? get profile => _profile;

  bool get isLoading => _isLoading;

  String? get errorMessage => _errorMessage;

  bool get hasProfile => _profile != null;

  Future<void> loadProfile({bool forceRefresh = false}) async {
    if (_isLoading) return;

    _isLoading = true;
    _errorMessage = null;
    _notifyListeners();

    try {
      _profile = await _profileRepository.getProfile(
        forceRefresh: forceRefresh,
      );

      if (_profile == null) {
        _errorMessage = 'Profile haipatikani.';
      }
    } catch (error) {
      _errorMessage = 'Imeshindikana kupata taarifa za profile.';
    } finally {
      _isLoading = false;
      _notifyListeners();
    }
  }

  Future<void> refresh() {
    return loadProfile(forceRefresh: true);
  }

  void _notifyListeners() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
