import 'base_sms_parser.dart';

class AirtelStandardParser extends BaseSmsParser {
  const AirtelStandardParser();

  @override
  String get networkCode => 'AIRTEL';

  @override
  SmsServiceType get serviceType => SmsServiceType.standard;

  @override
  SmsParseResult parse(String rawSms) {
    if (rawSms.trim().isEmpty) {
      return invalidMessage(rawSms, reason: 'SMS body is empty.');
    }

    return requiresFormatSpecification(
      rawSms,
      reason:
          'Official Airtel standard transaction SMS format '
          'has not yet been supplied. No fields were extracted.',
    );
  }
}
