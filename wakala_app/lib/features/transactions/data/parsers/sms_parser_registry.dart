import 'airtel_lipa_parser.dart';
import 'airtel_standard_parser.dart';
import 'base_sms_parser.dart';
import 'halopesa_lipa_parser.dart';
import 'halopesa_standard_parser.dart';
import 'mixx_yas_lipa_parser.dart';
import 'mixx_yas_standard_parser.dart';
import 'mpesa_lipa_parser.dart';
import 'mpesa_standard_parser.dart';

class SmsParserRegistry {
  SmsParserRegistry({List<BaseSmsParser>? parsers})
    : _parsers = List.unmodifiable(
        parsers ??
            const [
              AirtelStandardParser(),
              AirtelLipaParser(),
              HalopesaStandardParser(),
              HalopesaLipaParser(),
              MixxYasStandardParser(),
              MixxYasLipaParser(),
              MpesaStandardParser(),
              MpesaLipaParser(),
            ],
      );

  final List<BaseSmsParser> _parsers;

  List<BaseSmsParser> get parsers => _parsers;

  BaseSmsParser? findParser({
    required String networkCode,
    required SmsServiceType serviceType,
  }) {
    final normalizedCode = networkCode.trim().toUpperCase();

    for (final parser in _parsers) {
      if (parser.networkCode == normalizedCode &&
          parser.serviceType == serviceType) {
        return parser;
      }
    }

    return null;
  }

  SmsParseResult parse({
    required String networkCode,
    required SmsServiceType serviceType,
    required String rawSms,
  }) {
    final parser = findParser(
      networkCode: networkCode,
      serviceType: serviceType,
    );

    if (parser == null) {
      return SmsParseResult(
        rawSms: rawSms,
        networkCode: networkCode.trim().toUpperCase(),
        serviceType: serviceType,
        status: SmsParseStatus.unsupported,
        reason: 'No parser is registered for this network and service.',
      );
    }

    return parser.parse(rawSms);
  }

  bool supports({
    required String networkCode,
    required SmsServiceType serviceType,
  }) {
    return findParser(networkCode: networkCode, serviceType: serviceType) !=
        null;
  }
}
