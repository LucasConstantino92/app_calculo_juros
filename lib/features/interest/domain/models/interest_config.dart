class InterestConfig {
  const InterestConfig({
    required this.baseDate,
    required this.intervalDays,
    required this.monthlyInterestRate,
    required this.installmentAmount,
  });

  factory InterestConfig.initial() {
    final now = DateTime.now();
    return InterestConfig(
      baseDate: DateTime(now.year, now.month, now.day),
      intervalDays: 30,
      monthlyInterestRate: 2.0,
      installmentAmount: 0,
    );
  }

  factory InterestConfig.fromJson(Map<String, dynamic> json) {
    return InterestConfig(
      baseDate: DateTime.parse(json['baseDate'] as String),
      intervalDays: (json['intervalDays'] as num).toInt(),
      monthlyInterestRate: (json['monthlyInterestRate'] as num).toDouble(),
      installmentAmount: (json['installmentAmount'] as num).toDouble(),
    );
  }

  /// Data base para atualização dos valores e início das parcelas.
  final DateTime baseDate;

  /// Intervalo em dias entre cada parcela (ex: 7 para semanal, 30 para mensal).
  final int intervalDays;

  /// Taxa de juros ao mês em porcentagem (ex: 2.0 representa 2% ao mês).
  final double monthlyInterestRate;

  /// Valor pago em cada parcela (ex: 1500.0).
  final double installmentAmount;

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
    };
  }

  InterestConfig copyWith({
    DateTime? baseDate,
    int? intervalDays,
    double? monthlyInterestRate,
    double? installmentAmount,
  }) {
    return InterestConfig(
      baseDate: baseDate ?? this.baseDate,
      intervalDays: intervalDays ?? this.intervalDays,
      monthlyInterestRate: monthlyInterestRate ?? this.monthlyInterestRate,
      installmentAmount: installmentAmount ?? this.installmentAmount,
    );
  }
}
