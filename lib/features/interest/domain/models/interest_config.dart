enum PaymentMode {
  byAmount,
  byCount;

  static PaymentMode fromName(String? name) {
    return PaymentMode.values.firstWhere(
      (mode) => mode.name == name,
      orElse: () => PaymentMode.byAmount,
    );
  }
}

class InterestConfig {
  const InterestConfig({
    required this.baseDate,
    required this.intervalDays,
    required this.monthlyInterestRate,
    required this.installmentAmount,
    this.paymentMode = PaymentMode.byAmount,
    this.installmentCount = 1,
  });

  factory InterestConfig.initial() {
    final now = DateTime.now();
    return InterestConfig(
      baseDate: DateTime(now.year, now.month, now.day),
      intervalDays: 30,
      monthlyInterestRate: 2.0,
      installmentAmount: 0,
      paymentMode: PaymentMode.byAmount,
      installmentCount: 1,
    );
  }

  factory InterestConfig.fromJson(Map<String, dynamic> json) {
    return InterestConfig(
      baseDate: DateTime.parse(json['baseDate'] as String),
      intervalDays: (json['intervalDays'] as num).toInt(),
      monthlyInterestRate: (json['monthlyInterestRate'] as num).toDouble(),
      installmentAmount: (json['installmentAmount'] as num).toDouble(),
      paymentMode: PaymentMode.fromName(json['paymentMode'] as String?),
      installmentCount: (json['installmentCount'] as num?)?.toInt() ?? 1,
    );
  }

  /// Data base para atualização dos valores e início das parcelas.
  final DateTime baseDate;

  /// Intervalo em dias entre cada parcela (ex: 7 para semanal, 30 para mensal).
  final int intervalDays;

  /// Taxa de juros ao mês em porcentagem (ex: 2.0 representa 2% ao mês).
  final double monthlyInterestRate;

  /// Valor pago em cada parcela quando [paymentMode] == [PaymentMode.byAmount].
  final double installmentAmount;

  /// Define se o parcelamento é calculado por valor fixo ou por nº de parcelas.
  final PaymentMode paymentMode;

  /// Quantidade desejada de parcelas quando [paymentMode] == [PaymentMode.byCount].
  final int installmentCount;

  /// Taxa diária em % (base comercial de 30 dias).
  double get dailyInterestRate => monthlyInterestRate / 30.0;

  /// Taxa acumulada por período de parcela em %.
  double get periodInterestRate => dailyInterestRate * intervalDays;

  Map<String, dynamic> toJson() {
    return {
      'baseDate': baseDate.toIso8601String(),
      'intervalDays': intervalDays,
      'monthlyInterestRate': monthlyInterestRate,
      'installmentAmount': installmentAmount,
      'paymentMode': paymentMode.name,
      'installmentCount': installmentCount,
    };
  }

  InterestConfig copyWith({
    DateTime? baseDate,
    int? intervalDays,
    double? monthlyInterestRate,
    double? installmentAmount,
    PaymentMode? paymentMode,
    int? installmentCount,
  }) {
    return InterestConfig(
      baseDate: baseDate ?? this.baseDate,
      intervalDays: intervalDays ?? this.intervalDays,
      monthlyInterestRate: monthlyInterestRate ?? this.monthlyInterestRate,
      installmentAmount: installmentAmount ?? this.installmentAmount,
      paymentMode: paymentMode ?? this.paymentMode,
      installmentCount: installmentCount ?? this.installmentCount,
    );
  }
}
