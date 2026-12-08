import 'base_sms_parser.dart';

class HalopesaLipaParser extends BaseSmsParser {
  const HalopesaLipaParser();

  @override
  String get networkCode => 'HALOPESA';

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
          'Official HaloPesa Lipa transaction SMS format '
          'has not yet been supplied. No fields were extracted.',
    );
  }
}
