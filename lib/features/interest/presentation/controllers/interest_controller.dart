import 'package:juros_app/features/interest/data/calculations_local_repository.dart';
import 'package:juros_app/features/interest/domain/interest_calculator.dart';
import 'package:juros_app/features/interest/domain/models/calculation_result.dart';
import 'package:juros_app/features/interest/domain/models/debt_entry.dart';
import 'package:juros_app/features/interest/domain/models/interest_config.dart';
import 'package:juros_app/features/interest/domain/models/saved_calculation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'interest_controller.g.dart';

@Riverpod(keepAlive: true)
CalculationsLocalRepository calculationsLocalRepository(Ref ref) {
  return const CalculationsLocalRepository();
}

@Riverpod(keepAlive: true)
class CalculationsController extends _$CalculationsController {
  @override
  Future<List<SavedCalculation>> build() async {
    final repository = ref.read(calculationsLocalRepositoryProvider);
    final items = await repository.loadAll();
    final sorted = [...items]
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return sorted;
  }

  Future<void> _persist(List<SavedCalculation> next) async {
    final sorted = [...next]
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    state = AsyncData(sorted);
    await ref.read(calculationsLocalRepositoryProvider).saveAll(sorted);
  }

  List<SavedCalculation> get _current => state.value ?? const [];

  Future<SavedCalculation> createCalculation(String name) async {
    final now = DateTime.now();
    final trimmed = name.trim();
    final calculation = SavedCalculation(
      id: now.microsecondsSinceEpoch.toString(),
      name: trimmed.isEmpty ? 'Novo cálculo' : trimmed,
      config: InterestConfig.initial(),
      entries: const [],
      updatedAt: now,
    );

    await _persist([calculation, ..._current]);
    return calculation;
  }

  Future<void> renameCalculation(String calculationId, String newName) async {
    final trimmed = newName.trim();
    if (trimmed.isEmpty) return;

    final now = DateTime.now();
    final next = [
      for (final calc in _current)
        if (calc.id == calculationId)
          calc.copyWith(name: trimmed, updatedAt: now)
        else
          calc,
    ];
    await _persist(next);
  }

  Future<void> deleteCalculation(String calculationId) async {
    final next = _current.where((c) => c.id != calculationId).toList();
    await _persist(next);
  }

  Future<void> updateConfig(
    String calculationId, {
    DateTime? baseDate,
    int? intervalDays,
    double? monthlyInterestRate,
    double? installmentAmount,
    PaymentMode? paymentMode,
    int? installmentCount,
  }) async {
    final now = DateTime.now();
    final next = [
      for (final calc in _current)
        if (calc.id == calculationId)
          calc.copyWith(
            config: calc.config.copyWith(
              baseDate: baseDate,
              intervalDays: intervalDays,
              monthlyInterestRate: monthlyInterestRate,
              installmentAmount: installmentAmount,
              paymentMode: paymentMode,
              installmentCount: installmentCount,
            ),
            updatedAt: now,
          )
        else
          calc,
    ];
    await _persist(next);
  }

  Future<void> addEntry(
    String calculationId, {
    required double originalAmount,
    required DateTime originDate,
    String description = '',
  }) async {
    final now = DateTime.now();
    final newEntry = DebtEntry(
      id: now.microsecondsSinceEpoch.toString(),
      description: description.trim(),
      originalAmount: originalAmount,
      originDate: originDate,
    );

    final next = [
      for (final calc in _current)
        if (calc.id == calculationId)
          calc.copyWith(entries: [...calc.entries, newEntry], updatedAt: now)
        else
          calc,
    ];
    await _persist(next);
  }

  Future<void> updateEntry(String calculationId, DebtEntry updated) async {
    final now = DateTime.now();
    final next = [
      for (final calc in _current)
        if (calc.id == calculationId)
          calc.copyWith(
            entries: [
              for (final entry in calc.entries)
                if (entry.id == updated.id) updated else entry,
            ],
            updatedAt: now,
          )
        else
          calc,
    ];
    await _persist(next);
  }

  Future<void> removeEntry(String calculationId, String entryId) async {
    final now = DateTime.now();
    final next = [
      for (final calc in _current)
        if (calc.id == calculationId)
          calc.copyWith(
            entries: calc.entries.where((e) => e.id != entryId).toList(),
            updatedAt: now,
          )
        else
          calc,
    ];
    await _persist(next);
  }

  Future<void> clearEntries(String calculationId) async {
    final now = DateTime.now();
    final next = [
      for (final calc in _current)
        if (calc.id == calculationId)
          calc.copyWith(entries: const [], updatedAt: now)
        else
          calc,
    ];
    await _persist(next);
  }

  DebtEntry? findEntryById(String calculationId, String? entryId) {
    if (entryId == null) return null;
    for (final calc in _current) {
      if (calc.id == calculationId) {
        for (final entry in calc.entries) {
          if (entry.id == entryId) return entry;
        }
      }
    }
    return null;
  }
}

@riverpod
SavedCalculation? calculationById(Ref ref, String calculationId) {
  final calculations = ref.watch(calculationsControllerProvider).value;
  if (calculations == null) return null;
  for (final calc in calculations) {
    if (calc.id == calculationId) return calc;
  }
  return null;
}

@riverpod
CalculationResult? calculationResultById(Ref ref, String calculationId) {
  final calc = ref.watch(calculationByIdProvider(calculationId));
  if (calc == null) return null;
  return InterestCalculator.calculate(calc.config, calc.entries);
}
