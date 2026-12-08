import 'base_sms_parser.dart';

class MixxYasStandardParser extends BaseSmsParser {
  const MixxYasStandardParser();

  @override
  String get networkCode => 'MIXX_YAS';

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
          'Official Mixx by Yas standard transaction SMS format '
          'has not yet been supplied. No fields were extracted.',
    );
  }
}
