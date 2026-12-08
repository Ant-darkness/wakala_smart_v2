enum SmsServiceType { standard, lipa }

enum SmsParseStatus {
  requiresFormatSpecification,
  parsed,
  unsupported,
  invalid,
}

class SmsParseResult {
  const SmsParseResult({
    required this.rawSms,
    required this.networkCode,
    required this.serviceType,
    required this.status,
    this.reason,
    this.amount,
    this.currency,
    this.referenceNumber,
    this.counterpartyName,
    this.counterpartyPhone,
    this.transactionDate,
  });

  /// Ujumbe ghafi kama ulivyopokelewa.
  /// Usibadilishe au kuondoa sehemu zake wakati wa ingestion.
  final String rawSms;

  /// Code ya mtandao, kwa mfano AIRTEL au HALOPESA.
  final String networkCode;

  final SmsServiceType serviceType;
  final SmsParseStatus status;

  final String? reason;

  /// Hizi ni candidate fields tu.
  /// Hazithibitishi kuwa muamala ni halisi.
  final String? amount;
  final String? currency;
  final String? referenceNumber;
  final String? counterpartyName;
  final String? counterpartyPhone;
  final DateTime? transactionDate;

  bool get isParsed => status == SmsParseStatus.parsed;

  bool get requiresReview =>
      status == SmsParseStatus.requiresFormatSpecification ||
      status == SmsParseStatus.unsupported ||
      status == SmsParseStatus.invalid;

  bool get hasTransactionCandidate =>
      amount != null || referenceNumber != null || transactionDate != null;
}

abstract class BaseSmsParser {
  const BaseSmsParser();

  String get networkCode;

  SmsServiceType get serviceType;

  /// Parser huchambua maandishi pekee.
  ///
  /// Hairuhusiwi:
  /// - kuthibitisha uhalisi wa SMS;
  /// - kuandika transaction kwenye database;
  /// - kubadilisha account balance;
  /// - kuamua kuwa SMS iliyoforwardiwa ni ya kweli.
  SmsParseResult parse(String rawSms);

  SmsParseResult requiresFormatSpecification(
    String rawSms, {
    required String reason,
  }) {
    return SmsParseResult(
      rawSms: rawSms,
      networkCode: networkCode,
      serviceType: serviceType,
      status: SmsParseStatus.requiresFormatSpecification,
      reason: reason,
    );
  }

  SmsParseResult invalidMessage(String rawSms, {required String reason}) {
    return SmsParseResult(
      rawSms: rawSms,
      networkCode: networkCode,
      serviceType: serviceType,
      status: SmsParseStatus.invalid,
      reason: reason,
    );
  }
}
