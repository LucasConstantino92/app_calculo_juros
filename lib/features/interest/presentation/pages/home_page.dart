// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:juros_app/core/router/app_router.dart';
import 'package:juros_app/core/utils/formatters.dart';
import 'package:juros_app/features/interest/domain/models/calculation_result.dart';
import 'package:juros_app/features/interest/domain/models/interest_config.dart';
import 'package:juros_app/features/interest/presentation/controllers/interest_controller.dart';
import 'package:lm_core/lm_core.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  late final TextEditingController _rateController;
  late final TextEditingController _intervalController;
  late final TextEditingController _installmentController;

  @override
  void initState() {
    super.initState();
    final config = ref.read(interestControllerProvider).config;
    _rateController = TextEditingController(
      text: AppFormatters.number(config.monthlyInterestRate),
    );
    _intervalController = TextEditingController(
      text: config.intervalDays.toString(),
    );
    _installmentController = TextEditingController(
      text: AppFormatters.number(config.installmentAmount),
    );
  }

  @override
  void dispose() {
    _rateController.dispose();
    _intervalController.dispose();
    _installmentController.dispose();
    super.dispose();
  }

  void _syncControllersFromConfig(InterestConfig config) {
    _rateController.text = AppFormatters.number(config.monthlyInterestRate);
    _intervalController.text = config.intervalDays.toString();
    _installmentController.text = AppFormatters.number(
      config.installmentAmount,
    );
  }

  Future<void> _pickBaseDate(DateTime current) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      ref
          .read(interestControllerProvider.notifier)
          .updateConfig(baseDate: picked);
    }
  }

  Future<void> _confirmClearAll() async {
    final confirmed = await const AppDialog(
      title: 'Limpar lançamentos?',
      content:
          'Todos os valores lançados serão removidos para você começar '
          'um novo cálculo do zero.',
      defaultActionText: 'Limpar',
      cancelActionText: 'Cancelar',
    ).showAlertDialog(context);

    if (confirmed == true && mounted) {
      ref.read(interestControllerProvider.notifier).clearEntries();
      AppToastMessages('Lançamentos limpos.').show(context);
    }
  }

  Future<void> _confirmRemoveEntry(UpdatedDebtEntry item) async {
    final confirmed = await AppDialog(
      title: 'Remover lançamento?',
      content:
          'Deseja remover ${AppFormatters.currency(item.entry.originalAmount)} '
          'de ${AppFormatters.date(item.entry.originDate)}?',
      defaultActionText: 'Remover',
      cancelActionText: 'Cancelar',
    ).showAlertDialog(context);

    if (confirmed == true && mounted) {
      ref.read(interestControllerProvider.notifier).removeEntry(item.entry.id);
      AppToastMessages('Lançamento removido.').show(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(interestControllerProvider);
    final result = ref.watch(interestCalculationProvider);
    final config = state.config;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(
                'assets/icon/app_icon.png',
                width: 28,
                height: 28,
              ),
            ),
            gapM,
            const Text('Juros Fácil'),
          ],
        ),
        actions: [
          if (result.updatedEntries.isNotEmpty)
            AppShare(
              content: result.toShareableText(config),
              buttonLabel: null,
            ),
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'example') {
                ref.read(interestControllerProvider.notifier).loadExampleData();
                _syncControllersFromConfig(
                  ref.read(interestControllerProvider).config,
                );
                AppToastMessages('Exemplo da planilha carregado.')
                    .show(context);
              } else if (value == 'clear') {
                _confirmClearAll();
              }
            },
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: 'example',
                child: Text('Carregar exemplo da planilha'),
              ),
              PopupMenuItem(value: 'clear', child: Text('Limpar lançamentos')),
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
                  const ScheduleRoute().push(context);
                },
              ),
              gap,
              _ParametersCard(
                config: config,
                rateController: _rateController,
                intervalController: _intervalController,
                installmentController: _installmentController,
                onPickBaseDate: () => _pickBaseDate(config.baseDate),
                onRateChanged: (value) {
                  final parsed = AppFormatters.parseDouble(value);
                  if (parsed != null && parsed >= 0) {
                    ref
                        .read(interestControllerProvider.notifier)
                        .updateConfig(monthlyInterestRate: parsed);
                  }
                },
                onIntervalChanged: (value) {
                  final parsed = AppFormatters.parseInt(value);
                  if (parsed != null && parsed > 0) {
                    ref
                        .read(interestControllerProvider.notifier)
                        .updateConfig(intervalDays: parsed);
                  }
                },
                onQuickIntervalTap: (days) {
                  _intervalController.text = days.toString();
                  ref
                      .read(interestControllerProvider.notifier)
                      .updateConfig(intervalDays: days);
                },
                onInstallmentChanged: (value) {
                  final parsed = AppFormatters.parseDouble(value);
                  if (parsed != null && parsed > 0) {
                    ref
                        .read(interestControllerProvider.notifier)
                        .updateConfig(installmentAmount: parsed);
                  }
                },
              ),
              gap,
              Row(
                children: [
                  Expanded(
                    child: AppText.titleLarge(
                      context,
                      'Lançamentos (${result.updatedEntries.length})',
                      bold: true,
                    ),
                  ),
                  AppButton(
                    labelText: 'Adicionar',
                    icon: const Icon(Icons.add),
                    onPressed: () async {
                      const EntryFormRoute().push(context);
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
                          'Nenhum valor lançado ainda',
                          textAlign: TextAlign.center,
                        ),
                        gapS,
                        AppText.bodyMedium(
                          context,
                          'Adicione um ou mais valores com suas datas para '
                          'calcular os juros até a data base e simular as parcelas.',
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
                      onEdit: () =>
                          EntryFormRoute(entryId: item.entry.id).push(context),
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
    required this.rateController,
    required this.intervalController,
    required this.installmentController,
    required this.onPickBaseDate,
    required this.onRateChanged,
    required this.onIntervalChanged,
    required this.onQuickIntervalTap,
    required this.onInstallmentChanged,
  });

  final InterestConfig config;
  final TextEditingController rateController;
  final TextEditingController intervalController;
  final TextEditingController installmentController;
  final VoidCallback onPickBaseDate;
  final ValueChanged<String> onRateChanged;
  final ValueChanged<String> onIntervalChanged;
  final ValueChanged<int> onQuickIntervalTap;
  final ValueChanged<String> onInstallmentChanged;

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
                  labelText: 'Data base / 1ª parcela',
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
            gapM,
            AppTextField(
              'Valor das parcelas (R\$)',
              installmentController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              prefixText: 'R\$ ',
              textInputAction: TextInputAction.done,
              onChanged: onInstallmentChanged,
            ),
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
        ? 'Lançamento de ${AppFormatters.date(item.entry.originDate)}'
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
                      'Data: ${AppFormatters.date(item.entry.originDate)} • '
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
