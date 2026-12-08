import 'base_sms_parser.dart';

class HalopesaStandardParser extends BaseSmsParser {
  const HalopesaStandardParser();

  @override
  String get networkCode => 'HALOPESA';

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
          'Official HaloPesa standard transaction SMS format '
          'has not yet been supplied. No fields were extracted.',
    );
  }
}
