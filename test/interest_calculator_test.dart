import 'package:flutter_test/flutter_test.dart';
import 'package:juros_app/features/interest/domain/interest_calculator.dart';
import 'package:juros_app/features/interest/domain/models/debt_entry.dart';
import 'package:juros_app/features/interest/domain/models/interest_config.dart';

void main() {
  group('InterestCalculator', () {
    test('reproduces the exact spreadsheet values', () {
      final config = InterestConfig(
        baseDate: DateTime(2027, 1, 15),
        intervalDays: 7,
        monthlyInterestRate: 2.0,
        installmentAmount: 1500.0,
      );

      final entries = [
        DebtEntry(
          id: '1',
          originalAmount: 3716.66,
          originDate: DateTime(2026, 12, 5),
        ),
        DebtEntry(
          id: '2',
          originalAmount: 3666.68,
          originDate: DateTime(2026, 12, 6),
        ),
        DebtEntry(
          id: '3',
          originalAmount: 3716.66,
          originDate: DateTime(2026, 12, 20),
        ),
        DebtEntry(
          id: '4',
          originalAmount: 1833.33,
          originDate: DateTime(2026, 12, 21),
        ),
        DebtEntry(
          id: '5',
          originalAmount: 3666.66,
          originDate: DateTime(2026, 12, 21),
        ),
        DebtEntry(
          id: '6',
          originalAmount: 3666.66,
          originDate: DateTime(2027, 1, 5),
        ),
      ];

      final result = InterestCalculator.calculate(config, entries);

      expect(result.totalOriginal, 20266.65);
      expect(result.totalUpdatedAtBaseDate, 20646.55);
      expect(result.totalPreBaseInterest, 379.90);

      expect(result.updatedEntries[0].daysElapsed, 41);
      expect(result.updatedEntries[0].updatedAmount, 3818.25);
      expect(result.updatedEntries[1].daysElapsed, 40);
      expect(result.updatedEntries[1].updatedAmount, 3764.46);
      expect(result.updatedEntries[2].daysElapsed, 26);
      expect(result.updatedEntries[2].updatedAmount, 3781.08);
      expect(result.updatedEntries[3].daysElapsed, 25);
      expect(result.updatedEntries[3].updatedAmount, 1863.89);
      expect(result.updatedEntries[4].daysElapsed, 25);
      expect(result.updatedEntries[4].updatedAmount, 3727.77);
      expect(result.updatedEntries[5].daysElapsed, 10);
      expect(result.updatedEntries[5].updatedAmount, 3691.10);

      expect(result.installmentTooLow, isFalse);
      expect(result.installments.length, 15);

      // 1st installment: 15/01/2027
      expect(result.installments[0].dueDate, DateTime(2027, 1, 15));
      expect(result.installments[0].startingBalance, 20646.55);
      expect(result.installments[0].balanceAfterPayment, 19146.55);
      expect(result.installments[0].nextPeriodInterest, 89.35);

      // 2nd installment: 22/01/2027
      expect(result.installments[1].dueDate, DateTime(2027, 1, 22));
      expect(result.installments[1].startingBalance, 19235.90);
      expect(result.installments[1].balanceAfterPayment, 17735.90);
      expect(result.installments[1].nextPeriodInterest, 82.77);

      // 14th installment: 16/04/2027
      expect(result.installments[13].dueDate, DateTime(2027, 4, 16));
      expect(result.installments[13].startingBalance, 1785.74);
      expect(result.installments[13].balanceAfterPayment, 285.74);
      expect(result.installments[13].nextPeriodInterest, 1.33);

      // 15th (final) installment: 23/04/2027
      expect(result.installments[14].dueDate, DateTime(2027, 4, 23));
      expect(result.installments[14].startingBalance, 287.07);
      expect(result.installments[14].paymentAmount, 287.07);
      expect(result.installments[14].balanceAfterPayment, 0.0);
    });

    test('detects when installment is too low to amortize debt', () {
      final config = InterestConfig(
        baseDate: DateTime(2027, 1, 15),
        intervalDays: 30,
        monthlyInterestRate: 5.0,
        installmentAmount: 100.0,
      );

      final result = InterestCalculator.calculate(config, [
        DebtEntry(
          id: '1',
          originalAmount: 10000.0,
          originDate: DateTime(2027, 1, 15),
        ),
      ]);

      expect(result.installmentTooLow, isTrue);
    });

    test(
      'calculates exact installments in byCount mode for multiple duplicatas',
      () {
        final entries = [
          DebtEntry(
            id: '1',
            originalAmount: 3716.66,
            originDate: DateTime(2026, 12, 5),
          ),
          DebtEntry(
            id: '2',
            originalAmount: 3666.68,
            originDate: DateTime(2026, 12, 6),
          ),
          DebtEntry(
            id: '3',
            originalAmount: 3716.66,
            originDate: DateTime(2026, 12, 20),
          ),
          DebtEntry(
            id: '4',
            originalAmount: 1833.33,
            originDate: DateTime(2026, 12, 21),
          ),
          DebtEntry(
            id: '5',
            originalAmount: 3666.66,
            originDate: DateTime(2026, 12, 21),
          ),
          DebtEntry(
            id: '6',
            originalAmount: 3666.66,
            originDate: DateTime(2027, 1, 5),
          ),
        ];

        final config8x = InterestConfig(
          baseDate: DateTime(2027, 1, 15),
          intervalDays: 7,
          monthlyInterestRate: 2.0,
          installmentAmount: 0,
          paymentMode: PaymentMode.byCount,
          installmentCount: 8,
        );

        final result = InterestCalculator.calculate(config8x, entries);

        expect(result.totalUpdatedAtBaseDate, 20646.55);
        expect(result.installments.length, 8);
        expect(result.installments.last.balanceAfterPayment, 0.0);
        expect(result.installments.last.nextPeriodInterest, 0.0);

        // All installments are equal (within cent rounding on the final one)
        final firstPayment = result.installments.first.paymentAmount;
        for (final row in result.installments) {
          expect(
            (row.paymentAmount - firstPayment).abs(),
            lessThanOrEqualTo(0.05),
          );
        }
      },
    );
  });
}
