import 'base_sms_parser.dart';

class AirtelLipaParser extends BaseSmsParser {
  const AirtelLipaParser();

  @override
  String get networkCode => 'AIRTEL';

  @override
  SmsServiceType get serviceType => SmsServiceType.lipa;

  @override
  SmsParseResult parse(String rawSms) {
    if (rawSms.trim().isEmpty) {
      return invalidMessage(rawSms, reason: 'SMS body is empty.');
    }

    return requiresFormatSpecification(
      rawSms,
      reason:
          'Official Airtel Lipa transaction SMS format '
          'has not yet been supplied. No fields were extracted.',
    );
  }
}
