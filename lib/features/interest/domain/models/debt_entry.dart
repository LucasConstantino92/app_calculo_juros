class DebtEntry {
  const DebtEntry({
    required this.id,
    required this.originalAmount,
    required this.originDate,
    this.description = '',
  });

  final String id;
  final double originalAmount;
  final DateTime originDate;
  final String description;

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
