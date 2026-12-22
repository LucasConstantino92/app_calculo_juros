import 'package:juros_app/core/utils/formatters.dart';
import 'package:juros_app/features/interest/domain/models/debt_entry.dart';
import 'package:juros_app/features/interest/domain/models/interest_config.dart';

class UpdatedDebtEntry {
  const UpdatedDebtEntry({
    required this.entry,
    required this.daysElapsed,
    required this.interestPercent,
    required this.interestAmount,
    required this.updatedAmount,
  });

  final DebtEntry entry;
  final int daysElapsed;
  final double interestPercent;
  final double interestAmount;
  final double updatedAmount;
}

class InstallmentRow {
  const InstallmentRow({
    required this.number,
    required this.dueDate,
    required this.startingBalance,
    required this.paymentAmount,
    required this.balanceAfterPayment,
    required this.nextPeriodInterest,
  });

  final int number;
  final DateTime dueDate;
  final double startingBalance;
  final double paymentAmount;
  final double balanceAfterPayment;
  final double nextPeriodInterest;
}

class CalculationResult {
  const CalculationResult({
    required this.updatedEntries,
    required this.totalOriginal,
    required this.totalUpdatedAtBaseDate,
    required this.totalPreBaseInterest,
    required this.installments,
    required this.totalPaid,
    required this.totalInstallmentInterest,
    required this.totalInterestOverall,
    required this.installmentTooLow,
  });

  final List<UpdatedDebtEntry> updatedEntries;
  final double totalOriginal;
  final double totalUpdatedAtBaseDate;
  final double totalPreBaseInterest;
  final List<InstallmentRow> installments;
  final double totalPaid;
  final double totalInstallmentInterest;
  final double totalInterestOverall;
  final bool installmentTooLow;

  String toShareableText(InterestConfig config, {String? calculationName}) {
    final header =
        (calculationName != null && calculationName.trim().isNotEmpty)
        ? 'RESUMO DO CÁLCULO: ${calculationName.trim().toUpperCase()}'
        : 'RESUMO DO CÁLCULO DE JUROS';
    final installmentSummary =
        config.paymentMode == PaymentMode.byCount && installments.isNotEmpty
        ? '${installments.length}x de '
              '${AppFormatters.currency(installments.first.paymentAmount)} '
              'a cada ${config.intervalDays} dias'
        : '${AppFormatters.currency(config.installmentAmount)} '
              'a cada ${config.intervalDays} dias';

    final buffer = StringBuffer()
      ..writeln(header)
      ..writeln('Data base: ${AppFormatters.date(config.baseDate)}')
      ..writeln(
        'Juros: ${AppFormatters.percent(config.monthlyInterestRate)} ao mês '
        '(${AppFormatters.percent(config.dailyInterestRate, decimals: 3)}/dia)',
      )
      ..writeln('Parcelas: $installmentSummary')
      ..writeln('')
      ..writeln('NOTAS / DUPLICATAS ATUALIZADAS:');

    for (final item in updatedEntries) {
      final label = item.entry.description.isEmpty
          ? AppFormatters.date(item.entry.originDate)
          : '${item.entry.description} (${AppFormatters.date(item.entry.originDate)})';
      buffer.writeln(
        '- $label: ${AppFormatters.currency(item.entry.originalAmount)} '
        '-> ${AppFormatters.currency(item.updatedAmount)} '
        '(${item.daysElapsed} dias, ${AppFormatters.percent(item.interestPercent)})',
      );
    }

    buffer
      ..writeln('')
      ..writeln('Total original: ${AppFormatters.currency(totalOriginal)}')
      ..writeln(
        'Total atualizado na data base: ${AppFormatters.currency(totalUpdatedAtBaseDate)}',
      )
      ..writeln(
        'Juros até a data base: ${AppFormatters.currency(totalPreBaseInterest)}',
      );

    if (installments.isNotEmpty) {
      buffer
        ..writeln('')
        ..writeln('CRONOGRAMA (${installments.length} parcelas):');
      for (final row in installments) {
        buffer.writeln(
          '${row.number.toString().padLeft(2, '0')}. '
          '${AppFormatters.date(row.dueDate)} | '
          'Parcela: ${AppFormatters.currency(row.paymentAmount)} | '
          'Saldo após: ${AppFormatters.currency(row.balanceAfterPayment)}',
        );
      }
      buffer
        ..writeln('')
        ..writeln('Total pago: ${AppFormatters.currency(totalPaid)}')
        ..writeln(
          'Total de juros geral: ${AppFormatters.currency(totalInterestOverall)}',
        );
    }

    return buffer.toString();
  }
}
