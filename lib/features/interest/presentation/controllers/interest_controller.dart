import 'package:juros_app/features/interest/domain/interest_calculator.dart';
import 'package:juros_app/features/interest/domain/models/calculation_result.dart';
import 'package:juros_app/features/interest/domain/models/debt_entry.dart';
import 'package:juros_app/features/interest/domain/models/interest_config.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'interest_controller.g.dart';

class InterestState {
  const InterestState({
    required this.config,
    required this.entries,
  });

  final InterestConfig config;
  final List<DebtEntry> entries;

  InterestState copyWith({
    InterestConfig? config,
    List<DebtEntry>? entries,
  }) {
    return InterestState(
      config: config ?? this.config,
      entries: entries ?? this.entries,
    );
  }
}

@Riverpod(keepAlive: true)
class InterestController extends _$InterestController {
  @override
  InterestState build() {
    return _exampleState();
  }

  static InterestState _exampleState() {
    return InterestState(
      config: InterestConfig(
        baseDate: DateTime(2027, 1, 15),
        intervalDays: 7,
        monthlyInterestRate: 2.0,
        installmentAmount: 1500.0,
      ),
      entries: [
        DebtEntry(
          id: '1',
          description: 'Lançamento 1',
          originalAmount: 3716.66,
          originDate: DateTime(2026, 12, 5),
        ),
        DebtEntry(
          id: '2',
          description: 'Lançamento 2',
          originalAmount: 3666.68,
          originDate: DateTime(2026, 12, 6),
        ),
        DebtEntry(
          id: '3',
          description: 'Lançamento 3',
          originalAmount: 3716.66,
          originDate: DateTime(2026, 12, 20),
        ),
        DebtEntry(
          id: '4',
          description: 'Lançamento 4',
          originalAmount: 1833.33,
          originDate: DateTime(2026, 12, 21),
        ),
        DebtEntry(
          id: '5',
          description: 'Lançamento 5',
          originalAmount: 3666.66,
          originDate: DateTime(2026, 12, 21),
        ),
        DebtEntry(
          id: '6',
          description: 'Lançamento 6',
          originalAmount: 3666.66,
          originDate: DateTime(2027, 1, 5),
        ),
      ],
    );
  }

  void updateConfig({
    DateTime? baseDate,
    int? intervalDays,
    double? monthlyInterestRate,
    double? installmentAmount,
  }) {
    state = state.copyWith(
      config: state.config.copyWith(
        baseDate: baseDate,
        intervalDays: intervalDays,
        monthlyInterestRate: monthlyInterestRate,
        installmentAmount: installmentAmount,
      ),
    );
  }

  void addEntry({
    required double originalAmount,
    required DateTime originDate,
    String description = '',
  }) {
    final newEntry = DebtEntry(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      description: description.trim(),
      originalAmount: originalAmount,
      originDate: originDate,
    );
    state = state.copyWith(entries: [...state.entries, newEntry]);
  }

  void updateEntry(DebtEntry updated) {
    state = state.copyWith(
      entries: [
        for (final entry in state.entries)
          if (entry.id == updated.id) updated else entry,
      ],
    );
  }

  void removeEntry(String id) {
    state = state.copyWith(
      entries: state.entries.where((e) => e.id != id).toList(),
    );
  }

  void clearEntries() {
    state = state.copyWith(entries: const []);
  }

  void loadExampleData() {
    state = _exampleState();
  }

  DebtEntry? findEntryById(String? id) {
    if (id == null) return null;
    for (final entry in state.entries) {
      if (entry.id == id) return entry;
    }
    return null;
  }
}

@riverpod
CalculationResult interestCalculation(Ref ref) {
  final interestState = ref.watch(interestControllerProvider);
  return InterestCalculator.calculate(
    interestState.config,
    interestState.entries,
  );
}
