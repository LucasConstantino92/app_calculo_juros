// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:juros_app/core/router/app_router.dart';
import 'package:juros_app/core/utils/formatters.dart';
import 'package:juros_app/features/interest/domain/models/calculation_result.dart';
import 'package:juros_app/features/interest/domain/models/interest_config.dart';
import 'package:juros_app/features/interest/presentation/controllers/interest_controller.dart';
import 'package:juros_app/features/interest/presentation/pages/home_page.dart';
import 'package:lm_core/lm_core.dart';

class CalculationDetailPage extends ConsumerStatefulWidget {
  const CalculationDetailPage({required this.calculationId, super.key});

  final String calculationId;

  @override
  ConsumerState<CalculationDetailPage> createState() =>
      _CalculationDetailPageState();
}

class _CalculationDetailPageState extends ConsumerState<CalculationDetailPage> {
  final TextEditingController _rateController = TextEditingController();
  final TextEditingController _intervalController = TextEditingController();
  final TextEditingController _installmentController = TextEditingController();
  final TextEditingController _countController = TextEditingController();
  bool _initialized = false;

  @override
  void dispose() {
    _rateController.dispose();
    _intervalController.dispose();
    _installmentController.dispose();
    _countController.dispose();
    super.dispose();
  }

  void _syncControllersOnce(InterestConfig config) {
    if (_initialized) return;
    _initialized = true;
    _rateController.text = AppFormatters.number(config.monthlyInterestRate);
    _intervalController.text = config.intervalDays.toString();
    _installmentController.text = config.installmentAmount > 0
        ? AppFormatters.number(config.installmentAmount)
        : '';
    _countController.text = config.installmentCount.toString();
  }

  Future<void> _pickBaseDate(DateTime current) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      await ref
          .read(calculationsControllerProvider.notifier)
          .updateConfig(widget.calculationId, baseDate: picked);
    }
  }

  Future<void> _renameCalculation(String currentName) async {
    final nextName = await showCalculationNameDialog(
      context,
      title: 'Renomear cálculo',
      initialValue: currentName,
      confirmLabel: 'Salvar',
    );
    if (nextName == null || !mounted) return;

    await ref
        .read(calculationsControllerProvider.notifier)
        .renameCalculation(widget.calculationId, nextName);
    if (mounted) {
      AppToastMessages('Nome atualizado.').show(context);
    }
  }

  Future<void> _confirmClearAll() async {
    final confirmed = await const AppDialog(
      title: 'Limpar notas?',
      content: 'Todas as notas e duplicatas deste cálculo serão removidas.',
      defaultActionText: 'Limpar',
      cancelActionText: 'Cancelar',
    ).showAlertDialog(context);

    if (confirmed == true && mounted) {
      await ref
          .read(calculationsControllerProvider.notifier)
          .clearEntries(widget.calculationId);
      if (mounted) {
        AppToastMessages('Notas limpas.').show(context);
      }
    }
  }

  Future<void> _confirmRemoveEntry(UpdatedDebtEntry item) async {
    final confirmed = await AppDialog(
      title: 'Remover nota?',
      content:
          'Deseja remover ${AppFormatters.currency(item.entry.originalAmount)} '
          'com vencimento em ${AppFormatters.date(item.entry.originDate)}?',
      defaultActionText: 'Remover',
      cancelActionText: 'Cancelar',
    ).showAlertDialog(context);

    if (confirmed == true && mounted) {
      await ref
          .read(calculationsControllerProvider.notifier)
          .removeEntry(widget.calculationId, item.entry.id);
      if (mounted) {
        AppToastMessages('Nota removida.').show(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final calculation = ref.watch(
      calculationByIdProvider(widget.calculationId),
    );
    final result = ref.watch(
      calculationResultByIdProvider(widget.calculationId),
    );

    if (calculation == null || result == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Cálculo')),
        body: Center(
          child: AppText.bodyLarge(context, 'Cálculo não encontrado.'),
        ),
      );
    }

    final config = calculation.config;
    _syncControllersOnce(config);

    return Scaffold(
      appBar: AppBar(
        title: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: () => _renameCalculation(calculation.name),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    calculation.name,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                gapS,
                const Icon(Icons.edit_outlined, size: 18),
              ],
            ),
          ),
        ),
        actions: [
          if (result.updatedEntries.isNotEmpty)
            AppShare(
              content: result.toShareableText(
                config,
                calculationName: calculation.name,
              ),
              buttonLabel: null,
            ),
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'rename') {
                _renameCalculation(calculation.name);
              } else if (value == 'clear') {
                _confirmClearAll();
              }
            },
            itemBuilder: (context) => const [
              PopupMenuItem(value: 'rename', child: Text('Renomear cálculo')),
              PopupMenuItem(value: 'clear', child: Text('Limpar notas')),
            ],
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: CenterMaxWidth(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _SummaryCard(
                config: config,
                result: result,
                onOpenSchedule: () async {
                  ScheduleRoute(calculationId: widget.calculationId)
                      .push(context);
                },
              ),
              gap,
              _ParametersCard(
                config: config,
                result: result,
                rateController: _rateController,
                intervalController: _intervalController,
                installmentController: _installmentController,
                countController: _countController,
                onPickBaseDate: () => _pickBaseDate(config.baseDate),
                onRateChanged: (value) {
                  final parsed = AppFormatters.parseDouble(value);
                  if (parsed != null && parsed >= 0) {
                    ref
                        .read(calculationsControllerProvider.notifier)
                        .updateConfig(
                          widget.calculationId,
                          monthlyInterestRate: parsed,
                        );
                  }
                },
                onIntervalChanged: (value) {
                  final parsed = AppFormatters.parseInt(value);
                  if (parsed != null && parsed > 0) {
                    ref
                        .read(calculationsControllerProvider.notifier)
                        .updateConfig(
                          widget.calculationId,
                          intervalDays: parsed,
                        );
                  }
                },
                onQuickIntervalTap: (days) {
                  _intervalController.text = days.toString();
                  ref
                      .read(calculationsControllerProvider.notifier)
                      .updateConfig(widget.calculationId, intervalDays: days);
                },
                onPaymentModeChanged: (mode) {
                  ref
                      .read(calculationsControllerProvider.notifier)
                      .updateConfig(widget.calculationId, paymentMode: mode);
                },
                onInstallmentChanged: (value) {
                  final trimmed = value.trim();
                  if (trimmed.isEmpty) {
                    ref
                        .read(calculationsControllerProvider.notifier)
                        .updateConfig(
                          widget.calculationId,
                          installmentAmount: 0,
                        );
                    return;
                  }
                  final parsed = AppFormatters.parseDouble(trimmed);
                  if (parsed != null && parsed >= 0) {
                    ref
                        .read(calculationsControllerProvider.notifier)
                        .updateConfig(
                          widget.calculationId,
                          installmentAmount: parsed,
                        );
                  }
                },
                onCountChanged: (value) {
                  final parsed = AppFormatters.parseInt(value);
                  if (parsed != null && parsed > 0) {
                    ref
                        .read(calculationsControllerProvider.notifier)
                        .updateConfig(
                          widget.calculationId,
                          installmentCount: parsed,
                        );
                  }
                },
                onQuickCountTap: (count) {
                  _countController.text = count.toString();
                  ref
                      .read(calculationsControllerProvider.notifier)
                      .updateConfig(
                        widget.calculationId,
                        installmentCount: count,
                      );
                },
              ),
              gap,
              Row(
                children: [
                  Expanded(
                    child: AppText.titleLarge(
                      context,
                      'Notas / Duplicatas (${result.updatedEntries.length})',
                      bold: true,
                    ),
                  ),
                  AppButton(
                    labelText: 'Adicionar',
                    icon: const Icon(Icons.add),
                    onPressed: () async {
                      EntryFormRoute(calculationId: widget.calculationId)
                          .push(context);
                    },
                  ),
                ],
              ),
              gapM,
              if (result.updatedEntries.isEmpty)
                Card(
                  child: Padding(
                    padding: padDefault,
                    child: Column(
                      children: [
                        Icon(
                          Icons.receipt_long_outlined,
                          size: 40,
                          color: context.colorScheme.outline,
                        ),
                        gapM,
                        AppText.titleMedium(
                          context,
                          'Nenhuma nota adicionada ainda',
                          textAlign: TextAlign.center,
                        ),
                        gapS,
                        AppText.bodyMedium(
                          context,
                          'Adicione uma ou mais notas/duplicatas com suas datas '
                          'de vencimento para calcular os juros e simular as parcelas.',
                          textAlign: TextAlign.center,
                          color: context.colorScheme.onSurfaceVariant,
                        ),
                      ],
                    ),
                  ),
                )
              else
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: result.updatedEntries.length,
                  separatorBuilder: (_, _) => gapM,
                  itemBuilder: (context, index) {
                    final item = result.updatedEntries[index];
                    return _EntryTile(
                      item: item,
                      onEdit: () => EntryFormRoute(
                        calculationId: widget.calculationId,
                        entryId: item.entry.id,
                      ).push(context),
                      onDelete: () => _confirmRemoveEntry(item),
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

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.config,
    required this.result,
    required this.onOpenSchedule,
  });

  final InterestConfig config;
  final CalculationResult result;
  final Future<void> Function() onOpenSchedule;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;

    return Card(
      color: colorScheme.primaryContainer.withValues(alpha: 0.45),
      child: Padding(
        padding: padDefault,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppText.labelLarge(
              context,
              'Total atualizado em ${AppFormatters.date(config.baseDate)}',
              color: colorScheme.onPrimaryContainer,
            ),
            gapS,
            AppText.headline(
              context,
              AppFormatters.currency(result.totalUpdatedAtBaseDate),
              color: colorScheme.primary,
            ),
            gapM,
            Wrap(
              spacing: AppDimens.kPaddingL,
              runSpacing: AppDimens.kPaddingM,
              children: [
                _MetricItem(
                  label: 'Original',
                  value: AppFormatters.currency(result.totalOriginal),
                ),
                _MetricItem(
                  label: 'Juros até data base',
                  value: AppFormatters.currency(result.totalPreBaseInterest),
                ),
                _MetricItem(
                  label: 'Parcelas',
                  value: result.installmentTooLow
                      ? 'Parcela baixa'
                      : '${result.installments.length}x',
                ),
                if (result.installments.isNotEmpty)
                  _MetricItem(
                    label: 'Valor/parcela',
                    value: AppFormatters.currency(
                      result.installments.first.paymentAmount,
                    ),
                  ),
                _MetricItem(
                  label: 'Total a pagar',
                  value: AppFormatters.currency(result.totalPaid),
                ),
              ],
            ),
            if (result.installmentTooLow) ...[
              gapM,
              Container(
                padding: padM,
                decoration: BoxDecoration(
                  color: colorScheme.errorContainer,
                  borderRadius: AppDimens.defaultBorder(radius: 12),
                ),
                child: AppText.bodyMedium(
                  context,
                  'O valor da parcela é menor ou igual aos juros do período '
                  'e a dívida não diminui. Aumente o valor da parcela.',
                  color: colorScheme.onErrorContainer,
                ),
              ),
            ],
            if (result.installments.isNotEmpty) ...[
              gap,
              AppButton(
                labelText:
                    'Ver cronograma (${result.installments.length} parcelas)',
                icon: const Icon(Icons.calendar_month),
                onPressed: onOpenSchedule,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _MetricItem extends StatelessWidget {
  const _MetricItem({required this.label, required this.value});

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
        AppText.bodyLarge(context, value, bold: true),
      ],
    );
  }
}

class _ParametersCard extends StatelessWidget {
  const _ParametersCard({
    required this.config,
    required this.result,
    required this.rateController,
    required this.intervalController,
    required this.installmentController,
    required this.countController,
    required this.onPickBaseDate,
    required this.onRateChanged,
    required this.onIntervalChanged,
    required this.onQuickIntervalTap,
    required this.onPaymentModeChanged,
    required this.onInstallmentChanged,
    required this.onCountChanged,
    required this.onQuickCountTap,
  });

  final InterestConfig config;
  final CalculationResult result;
  final TextEditingController rateController;
  final TextEditingController intervalController;
  final TextEditingController installmentController;
  final TextEditingController countController;
  final VoidCallback onPickBaseDate;
  final ValueChanged<String> onRateChanged;
  final ValueChanged<String> onIntervalChanged;
  final ValueChanged<int> onQuickIntervalTap;
  final ValueChanged<PaymentMode> onPaymentModeChanged;
  final ValueChanged<String> onInstallmentChanged;
  final ValueChanged<String> onCountChanged;
  final ValueChanged<int> onQuickCountTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: padDefault,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppText.titleMedium(context, 'Parâmetros do cálculo'),
            gapM,
            InkWell(
              borderRadius: AppDimens.defaultBorder(),
              onTap: onPickBaseDate,
              child: InputDecorator(
                decoration: InputDecoration(
                  labelText: 'Data do pagamento / 1ª parcela',
                  prefixIcon: const Icon(Icons.event),
                  suffixIcon: const Icon(Icons.edit_calendar_outlined),
                  border: OutlineInputBorder(
                    borderRadius: AppDimens.defaultBorder(),
                  ),
                ),
                child: AppText.bodyLarge(
                  context,
                  AppFormatters.date(config.baseDate),
                ),
              ),
            ),
            gapM,
            Row(
              children: [
                Expanded(
                  child: AppTextField(
                    'Juros ao mês (%)',
                    rateController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    prefixIcon: const Icon(Icons.percent),
                    onChanged: onRateChanged,
                  ),
                ),
                gapM,
                Expanded(
                  child: AppTextField(
                    'Intervalo (dias)',
                    intervalController,
                    keyboardType: TextInputType.number,
                    prefixIcon: const Icon(Icons.timelapse),
                    onChanged: onIntervalChanged,
                  ),
                ),
              ],
            ),
            gapS,
            Wrap(
              spacing: AppDimens.kPaddingM,
              children: [
                for (final days in [7, 15, 30])
                  ChoiceChip(
                    label: Text('$days dias'),
                    selected: config.intervalDays == days,
                    onSelected: (_) => onQuickIntervalTap(days),
                  ),
              ],
            ),
            gap,
            AppText.labelLarge(context, 'Como deseja parcelar?', bold: true),
            gapS,
            SegmentedButton<PaymentMode>(
              segments: const [
                ButtonSegment(
                  value: PaymentMode.byAmount,
                  label: Text('Valor (R\$)'),
                  icon: Icon(Icons.attach_money),
                ),
                ButtonSegment(
                  value: PaymentMode.byCount,
                  label: Text('Nº parcelas'),
                  icon: Icon(Icons.format_list_numbered),
                ),
              ],
              selected: {config.paymentMode},
              onSelectionChanged: (selection) {
                onPaymentModeChanged(selection.first);
              },
            ),
            gapM,
            if (config.paymentMode == PaymentMode.byAmount)
              AppTextField(
                'Valor das parcelas (R\$)',
                installmentController,
                hintText: 'Ex.: 1500,00',
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                prefixText: 'R\$ ',
                textInputAction: TextInputAction.done,
                onChanged: onInstallmentChanged,
              )
            else ...[
              AppTextField(
                'Quantidade de parcelas',
                countController,
                hintText: 'Ex.: 7, 8, 10...',
                keyboardType: TextInputType.number,
                prefixIcon: const Icon(Icons.tag),
                textInputAction: TextInputAction.done,
                onChanged: onCountChanged,
              ),
              gapS,
              Wrap(
                spacing: AppDimens.kPaddingM,
                runSpacing: AppDimens.kPaddingS,
                children: [
                  for (final count in [3, 5, 6, 7, 8, 10, 12])
                    ChoiceChip(
                      label: Text('${count}x'),
                      selected: config.installmentCount == count,
                      onSelected: (_) => onQuickCountTap(count),
                    ),
                ],
              ),
              if (result.installments.isNotEmpty) ...[
                gapM,
                Container(
                  padding: padM,
                  decoration: BoxDecoration(
                    color: context.colorScheme.primaryContainer.withValues(
                      alpha: 0.4,
                    ),
                    borderRadius: AppDimens.defaultBorder(radius: 12),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      AppText.bodyMedium(
                        context,
                        'Parcela calculada (${result.installments.length}x):',
                      ),
                      AppText.titleMedium(
                        context,
                        AppFormatters.currency(
                          result.installments.first.paymentAmount,
                        ),
                        color: context.colorScheme.primary,
                      ),
                    ],
                  ),
                ),
              ],
            ],
            gapM,
            Container(
              padding: padM,
              decoration: BoxDecoration(
                color: context.colorScheme.surfaceContainerHighest.withValues(
                  alpha: 0.5,
                ),
                borderRadius: AppDimens.defaultBorder(radius: 12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  AppText.bodySmall(
                    context,
                    'Juros/dia: ${AppFormatters.percent(config.dailyInterestRate, decimals: 3)}',
                    color: context.colorScheme.onSurfaceVariant,
                  ),
                  AppText.bodySmall(
                    context,
                    'Juros/${config.intervalDays}d: ${AppFormatters.percent(config.periodInterestRate)}',
                    color: context.colorScheme.onSurfaceVariant,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EntryTile extends StatelessWidget {
  const _EntryTile({
    required this.item,
    required this.onEdit,
    required this.onDelete,
  });

  final UpdatedDebtEntry item;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final title = item.entry.description.isEmpty
        ? 'Nota venc. ${AppFormatters.date(item.entry.originDate)}'
        : item.entry.description;

    return Card(
      child: InkWell(
        borderRadius: AppDimens.defaultBorder(),
        onTap: onEdit,
        child: Padding(
          padding: padDefault,
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText.titleSmall(context, title),
                    gapS,
                    AppText.bodySmall(
                      context,
                      'Venc.: ${AppFormatters.date(item.entry.originDate)} • '
                      '${item.daysElapsed} dias • '
                      '${AppFormatters.percent(item.interestPercent)}',
                      color: context.colorScheme.onSurfaceVariant,
                    ),
                    gapS,
                    AppText.bodySmall(
                      context,
                      'Original: ${AppFormatters.currency(item.entry.originalAmount)} '
                      '(+${AppFormatters.currency(item.interestAmount)})',
                      color: context.colorScheme.onSurfaceVariant,
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  AppText.titleMedium(
                    context,
                    AppFormatters.currency(item.updatedAmount),
                    color: context.colorScheme.primary,
                  ),
                  IconButton(
                    onPressed: onDelete,
                    icon: const Icon(Icons.delete_outline),
                    tooltip: 'Remover',
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
