import '../parsers/base_sms_parser.dart';

class SmsRuleModel {
  const SmsRuleModel({
    required this.networkCode,
    required this.serviceType,
    required this.formatSpecification,
    this.version,
  });

  final String networkCode;
  final SmsServiceType serviceType;

  /// Maelezo ya format yaliyotolewa na chanzo rasmi.
  /// Hayapaswi kuwa regex au format iliyokisiwa.
  final String formatSpecification;

  final String? version;

  bool get isSpecified => formatSpecification.trim().isNotEmpty;
}
