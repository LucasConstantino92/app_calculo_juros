import 'package:juros_app/features/interest/domain/models/debt_entry.dart';
import 'package:juros_app/features/interest/domain/models/interest_config.dart';

class SavedCalculation {
  const SavedCalculation({
    required this.id,
    required this.name,
    required this.config,
    required this.entries,
    required this.updatedAt,
  });

  factory SavedCalculation.fromJson(Map<String, dynamic> json) {
    final rawEntries = (json['entries'] as List<dynamic>? ?? const []);
    return SavedCalculation(
      id: json['id'] as String,
      name: json['name'] as String,
      config: InterestConfig.fromJson(json['config'] as Map<String, dynamic>),
      entries: rawEntries
          .map((e) => DebtEntry.fromJson(e as Map<String, dynamic>))
          .toList(),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  final String id;
  final String name;
  final InterestConfig config;
  final List<DebtEntry> entries;
  final DateTime updatedAt;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'config': config.toJson(),
      'entries': entries.map((e) => e.toJson()).toList(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  SavedCalculation copyWith({
    String? id,
    String? name,
    InterestConfig? config,
    List<DebtEntry>? entries,
    DateTime? updatedAt,
  }) {
    return SavedCalculation(
      id: id ?? this.id,
      name: name ?? this.name,
      config: config ?? this.config,
      entries: entries ?? this.entries,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
