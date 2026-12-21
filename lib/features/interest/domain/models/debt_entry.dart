class DebtEntry {
  const DebtEntry({
    required this.id,
    required this.originalAmount,
    required this.originDate,
    this.description = '',
  });

  factory DebtEntry.fromJson(Map<String, dynamic> json) {
    return DebtEntry(
      id: json['id'] as String,
      originalAmount: (json['originalAmount'] as num).toDouble(),
      originDate: DateTime.parse(json['originDate'] as String),
      description: (json['description'] as String?) ?? '',
    );
  }

  final String id;
  final double originalAmount;
  final DateTime originDate;
  final String description;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'originalAmount': originalAmount,
      'originDate': originDate.toIso8601String(),
      'description': description,
    };
  }

  DebtEntry copyWith({
    String? id,
    double? originalAmount,
    DateTime? originDate,
    String? description,
  }) {
    return DebtEntry(
      id: id ?? this.id,
      originalAmount: originalAmount ?? this.originalAmount,
      originDate: originDate ?? this.originDate,
      description: description ?? this.description,
    );
  }
}
