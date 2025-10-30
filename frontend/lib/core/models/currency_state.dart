class CurrencyRate {
  final String currency;
  final String symbol;
  final double rate;

  CurrencyRate({
    required this.currency,
    required this.rate,
    required this.symbol,
  });

  factory CurrencyRate.fromJson(Map<String, dynamic> json) {
    return CurrencyRate(
      currency: json['currency'] as String,
      symbol: json['symbol'] as String,
      rate: (json['rate'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {'currency': currency, 'rate': rate};
  }
}

class ExchangeRatesResponse {
  final bool success;
  final String message;
  final List<CurrencyRate> data;
  final Map<String, dynamic> meta;

  ExchangeRatesResponse({
    required this.success,
    required this.message,
    required this.data,
    required this.meta,
  });

  factory ExchangeRatesResponse.fromJson(Map<String, dynamic> json) {
    return ExchangeRatesResponse(
      success: json['success'] as bool,
      message: json['message'] as String,
      data: (json['data'] as List)
          .map((item) => CurrencyRate.fromJson(item as Map<String, dynamic>))
          .toList(),
      meta: json['meta'] as Map<String, dynamic>,
    );
  }
}
