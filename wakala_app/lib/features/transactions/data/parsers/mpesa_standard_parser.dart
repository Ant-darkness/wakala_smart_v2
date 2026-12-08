import 'base_sms_parser.dart';

class MpesaStandardParser extends BaseSmsParser {
  const MpesaStandardParser();

  @override
  String get networkCode => 'MPESA';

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
          'Official M-Pesa standard transaction SMS format '
          'has not yet been supplied. No fields were extracted.',
    );
  }
}
