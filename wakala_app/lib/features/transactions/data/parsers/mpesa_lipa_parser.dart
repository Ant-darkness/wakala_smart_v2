import 'base_sms_parser.dart';

class MpesaLipaParser extends BaseSmsParser {
  const MpesaLipaParser();

  @override
  String get networkCode => 'MPESA';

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
          'Official M-Pesa Lipa transaction SMS format '
          'has not yet been supplied. No fields were extracted.',
    );
  }
}
