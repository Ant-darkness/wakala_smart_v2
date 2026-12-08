class LoginRequestModel {
  const LoginRequestModel({
    required this.phoneNumber,
    required this.password,
    this.deviceId,
    this.deviceName,
    this.devicePlatform,
  });

  final String phoneNumber;
  final String password;

  /// Stable installation/device identifier, when available.
  final String? deviceId;

  final String? deviceName;
  final String? devicePlatform;

  Map<String, dynamic> toJson() {
    return {
      'phone_number': phoneNumber.trim(),
      'password': password,
      if (_hasValue(deviceId)) 'device_id': deviceId!.trim(),
      if (_hasValue(deviceName)) 'device_name': deviceName!.trim(),
      if (_hasValue(devicePlatform)) 'device_platform': devicePlatform!.trim(),
    };
  }

  static bool _hasValue(String? value) =>
      value != null && value.trim().isNotEmpty;
}
