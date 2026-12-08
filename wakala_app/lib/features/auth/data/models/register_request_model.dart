class RegisterRequestModel {
  const RegisterRequestModel({
    required this.fullName,
    required this.phoneNumber,
    required this.password,
    required this.accountType,
    this.email,
    this.businessName,
    this.deviceId,
    this.deviceName,
    this.devicePlatform,
  });

  final String fullName;
  final String phoneNumber;
  final String password;

  /// Account type selected by the user during registration.
  ///
  /// The accepted values must match the backend contract.
  final String accountType;

  final String? email;
  final String? businessName;
  final String? deviceId;
  final String? deviceName;
  final String? devicePlatform;

  Map<String, dynamic> toJson() {
    return {
      'full_name': fullName.trim(),
      'phone_number': phoneNumber.trim(),
      'password': password,
      'account_type': accountType.trim(),
      if (_hasValue(email)) 'email': email!.trim(),
      if (_hasValue(businessName)) 'business_name': businessName!.trim(),
      if (_hasValue(deviceId)) 'device_id': deviceId!.trim(),
      if (_hasValue(deviceName)) 'device_name': deviceName!.trim(),
      if (_hasValue(devicePlatform)) 'device_platform': devicePlatform!.trim(),
    };
  }

  static bool _hasValue(String? value) =>
      value != null && value.trim().isNotEmpty;
}
