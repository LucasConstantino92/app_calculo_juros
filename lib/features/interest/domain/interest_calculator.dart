import 'dart:math' as math;

import 'package:juros_app/features/interest/domain/models/calculation_result.dart';
import 'package:juros_app/features/interest/domain/models/debt_entry.dart';
import 'package:juros_app/features/interest/domain/models/interest_config.dart';

class InterestCalculator {
  const InterestCalculator._();

  static const int _maxInstallments = 1000;

  static double _round2(double value) => (value * 100).roundToDouble() / 100;

  static DateTime _dateOnly(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  static CalculationResult calculate(
    InterestConfig config,
    List<DebtEntry> entries,
  ) {
    final baseDate = _dateOnly(config.baseDate);
    final dailyRatePercent = config.dailyInterestRate;
    final periodRateFraction = config.periodInterestRate / 100.0;

    final updatedEntries = <UpdatedDebtEntry>[];
    double totalOriginal = 0;
    double totalUpdated = 0;

    for (final entry in entries) {
      final originDate = _dateOnly(entry.originDate);
      final daysElapsed = math.max(0, baseDate.difference(originDate).inDays);
      final interestPercent = daysElapsed * dailyRatePercent;
      final updatedAmount = _round2(
        entry.originalAmount * (1 + (interestPercent / 100.0)),
      );
      final interestAmount = _round2(updatedAmount - entry.originalAmount);

      totalOriginal = _round2(totalOriginal + entry.originalAmount);
      totalUpdated = _round2(totalUpdated + updatedAmount);

      updatedEntries.add(
        UpdatedDebtEntry(
          entry: entry,
          daysElapsed: daysElapsed,
          interestPercent: interestPercent,
          interestAmount: interestAmount,
          updatedAmount: updatedAmount,
        ),
      );
    }

    final totalPreBaseInterest = _round2(totalUpdated - totalOriginal);

    final installments = <InstallmentRow>[];
    bool installmentTooLow = false;
    double totalPaid = 0;
    double totalInstallmentInterest = 0;

    if (totalUpdated > 0 &&
        config.installmentAmount > 0 &&
        config.intervalDays > 0) {
      double currentBalance = totalUpdated;
      int number = 1;

      while (currentBalance > 0 && number <= _maxInstallments) {
        final dueDate = baseDate.add(
          Duration(days: config.intervalDays * (number - 1)),
        );
        final payment = math.min(currentBalance, config.installmentAmount);
        final balanceAfterPayment = _round2(currentBalance - payment);
        final nextInterest = balanceAfterPayment > 0
            ? _round2(balanceAfterPayment * periodRateFraction)
            : 0.0;

        installments.add(
          InstallmentRow(
            number: number,
            dueDate: dueDate,
            startingBalance: currentBalance,
            paymentAmount: payment,
            balanceAfterPayment: balanceAfterPayment,
            nextPeriodInterest: nextInterest,
          ),
        );

        totalPaid = _round2(totalPaid + payment);
        totalInstallmentInterest = _round2(
          totalInstallmentInterest + nextInterest,
        );

        if (balanceAfterPayment <= 0) {
          break;
        }

        final nextBalance = _round2(balanceAfterPayment + nextInterest);
        if (nextBalance >= currentBalance) {
          installmentTooLow = true;
          break;
        }

        currentBalance = nextBalance;
        number++;
      }
    }

    final totalInterestOverall = totalPaid > 0
        ? _round2(totalPaid - totalOriginal)
        : totalPreBaseInterest;

    return CalculationResult(
      updatedEntries: updatedEntries,
      totalOriginal: totalOriginal,
      totalUpdatedAtBaseDate: totalUpdated,
      totalPreBaseInterest: totalPreBaseInterest,
      installments: installments,
      totalPaid: totalPaid,
      totalInstallmentInterest: totalInstallmentInterest,
      totalInterestOverall: totalInterestOverall,
      installmentTooLow: installmentTooLow,
    );
  }
}
