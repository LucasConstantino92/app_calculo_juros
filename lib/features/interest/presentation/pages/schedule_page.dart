// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:juros_app/core/utils/formatters.dart';
import 'package:juros_app/features/interest/domain/models/calculation_result.dart';
import 'package:juros_app/features/interest/presentation/controllers/interest_controller.dart';
import 'package:lm_core/lm_core.dart';

class SchedulePage extends ConsumerWidget {
  const SchedulePage({required this.calculationId, super.key});

  final String calculationId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final calculation = ref.watch(calculationByIdProvider(calculationId));
    final result = ref.watch(calculationResultByIdProvider(calculationId));

    if (calculation == null || result == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Cronograma de Parcelas')),
        body: Center(
          child: AppText.bodyLarge(context, 'Cálculo não encontrado.'),
        ),
      );
    }

    final config = calculation.config;

    return Scaffold(
      appBar: AppBar(
        title: Text('Parcelas • ${calculation.name}'),
        actions: [
          if (result.installments.isNotEmpty)
            AppShare(
              content: result.toShareableText(
                config,
                calculationName: calculation.name,
              ),
              buttonLabel: null,
            ),
        ],
      ),
      body: SingleChildScrollView(
        child: CenterMaxWidth(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                color: context.colorScheme.primaryContainer.withValues(
                  alpha: 0.45,
                ),
                child: Padding(
                  padding: padDefault,
                  child: Wrap(
                    spacing: AppDimens.kPaddingXL,
                    runSpacing: AppDimens.kPaddingM,
                    children: [
                      _HeaderStat(
                        label: 'Parcelas',
                        value: '${result.installments.length}x',
                      ),
                      _HeaderStat(
                        label: 'Saldo inicial',
                        value: AppFormatters.currency(
                          result.totalUpdatedAtBaseDate,
                        ),
                      ),
                      _HeaderStat(
                        label: 'Total pago',
                        value: AppFormatters.currency(result.totalPaid),
                      ),
                      _HeaderStat(
                        label: 'Juros no parcelamento',
                        value: AppFormatters.currency(
                          result.totalInstallmentInterest,
                        ),
                      ),
                      _HeaderStat(
                        label: 'Juros total geral',
                        value: AppFormatters.currency(
                          result.totalInterestOverall,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              gap,
              if (result.installments.isEmpty)
                Card(
                  child: Padding(
                    padding: padDefault,
                    child: AppText.bodyMedium(
                      context,
                      'Adicione notas/duplicatas e informe o valor ou número '
                      'de parcelas para visualizar o cronograma.',
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              else
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: result.installments.length,
                  separatorBuilder: (_, _) => gapM,
                  itemBuilder: (context, index) {
                    return _InstallmentCard(
                      row: result.installments[index],
                      intervalDays: config.intervalDays,
                    );
                  },
                ),
              gapXL,
            ],
          ),
        ),
      ),
    );
  }
}

class _HeaderStat extends StatelessWidget {
  const _HeaderStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppText.labelSmall(
          context,
          label,
          color: context.colorScheme.onSurfaceVariant,
        ),
        AppText.titleMedium(context, value),
      ],
    );
  }
}

class _InstallmentCard extends StatelessWidget {
  const _InstallmentCard({required this.row, required this.intervalDays});

  final InstallmentRow row;
  final int intervalDays;

  @override
  Widget build(BuildContext context) {
    final isFinal = row.balanceAfterPayment <= 0;

    return Card(
      child: Padding(
        padding: padDefault,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundColor: isFinal
                      ? context.colorScheme.primary
                      : context.colorScheme.secondaryContainer,
                  foregroundColor: isFinal
                      ? context.colorScheme.onPrimary
                      : context.colorScheme.onSecondaryContainer,
                  child: Text('${row.number}'),
                ),
                gapM,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppText.titleSmall(
                        context,
                        AppFormatters.date(row.dueDate),
                      ),
                      if (isFinal)
                        AppText.labelSmall(
                          context,
                          'Quitação final',
                          color: context.colorScheme.primary,
                          bold: true,
                        ),
                    ],
                  ),
                ),
                AppText.titleMedium(
                  context,
                  AppFormatters.currency(row.paymentAmount),
                  color: context.colorScheme.primary,
                ),
              ],
            ),
            gapM,
            const Divider(height: 1),
            gapM,
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _CellInfo(
                  label: 'Saldo antes',
                  value: AppFormatters.currency(row.startingBalance),
                ),
                _CellInfo(
                  label: 'Saldo após',
                  value: AppFormatters.currency(row.balanceAfterPayment),
                ),
                _CellInfo(
                  label: 'Juros (+${intervalDays}d)',
                  value: AppFormatters.currency(row.nextPeriodInterest),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CellInfo extends StatelessWidget {
  const _CellInfo({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppText.labelSmall(
          context,
          label,
          color: context.colorScheme.onSurfaceVariant,
        ),
        AppText.bodyMedium(context, value, bold: true),
      ],
    );
  }
}
