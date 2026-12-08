import '../data/parsers/base_sms_parser.dart';
import '../data/parsers/sms_parser_registry.dart';

class SmsIngestionController {
  SmsIngestionController({required this._parserRegistry});

  final SmsParserRegistry _parserRegistry;

  SmsParseResult parseMessage({
    required String rawSms,
    required String networkCode,
    required SmsServiceType serviceType,
  }) {
    return _parserRegistry.parse(
      rawSms: rawSms,
      networkCode: networkCode,
      serviceType: serviceType,
    );
  }

  bool supportsNetwork({
    required String networkCode,
    required SmsServiceType serviceType,
  }) {
    return _parserRegistry.supports(
      networkCode: networkCode,
      serviceType: serviceType,
    );
  }

  List<BaseSmsParser> get registeredParsers {
    return _parserRegistry.parsers;
  }
}
