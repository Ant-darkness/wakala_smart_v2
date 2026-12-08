import 'base_sms_parser.dart';

class MixxYasLipaParser extends BaseSmsParser {
  const MixxYasLipaParser();

  @override
  String get networkCode => 'MIXX_YAS';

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
          'Official Mixx by Yas Lipa transaction SMS format '
          'has not yet been supplied. No fields were extracted.',
    );
  }
}
