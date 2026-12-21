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

  /// Calcula o valor da parcela fixa (Price antecipada, com 1ª parcela na data base)
  /// para quitar [principal] em exatamente [count] parcelas com taxa [periodRateFraction]
  /// aplicada sobre o saldo restante a cada período.
  static double _computeFixedInstallment({
    required double principal,
    required int count,
    required double periodRateFraction,
  }) {
    if (count <= 1) return _round2(principal);
    if (periodRateFraction <= 0) return _round2(principal / count);

    final factorN = math.pow(1 + periodRateFraction, count).toDouble();
    final factorNMinus1 = math
        .pow(1 + periodRateFraction, count - 1)
        .toDouble();
    final rawPayment =
        principal * (periodRateFraction * factorNMinus1) / (factorN - 1);
    return _round2(rawPayment);
  }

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

    if (totalUpdated > 0 && config.intervalDays > 0) {
      if (config.paymentMode == PaymentMode.byCount &&
          config.installmentCount > 0) {
        final targetCount = math.min(config.installmentCount, _maxInstallments);
        final fixedPayment = _computeFixedInstallment(
          principal: totalUpdated,
          count: targetCount,
          periodRateFraction: periodRateFraction,
        );

        double currentBalance = totalUpdated;
        for (int number = 1; number <= targetCount; number++) {
          final dueDate = baseDate.add(
            Duration(days: config.intervalDays * (number - 1)),
          );
          final isLast = number == targetCount;
          final payment = isLast
              ? currentBalance
              : math.min(currentBalance, fixedPayment);
          final balanceAfterPayment = _round2(currentBalance - payment);
          final nextInterest = (!isLast && balanceAfterPayment > 0)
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

          currentBalance = _round2(balanceAfterPayment + nextInterest);
        }
      } else if (config.paymentMode == PaymentMode.byAmount &&
          config.installmentAmount > 0) {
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
