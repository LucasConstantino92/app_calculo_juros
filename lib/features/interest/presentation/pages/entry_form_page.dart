import 'dart:math' as math;

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:juros_app/core/utils/formatters.dart';
import 'package:juros_app/features/interest/domain/models/debt_entry.dart';
import 'package:juros_app/features/interest/presentation/controllers/interest_controller.dart';
import 'package:lm_core/lm_core.dart';

class EntryFormPage extends ConsumerStatefulWidget {
  const EntryFormPage({required this.calculationId, this.entryId, super.key});

  final String calculationId;
  final String? entryId;

  @override
  ConsumerState<EntryFormPage> createState() => _EntryFormPageState();
}

class _EntryFormPageState extends ConsumerState<EntryFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _descriptionController;
  late final TextEditingController _amountController;
  late DateTime _originDate;
  DebtEntry? _existingEntry;

  @override
  void initState() {
    super.initState();
    final controller = ref.read(calculationsControllerProvider.notifier);
    _existingEntry = controller.findEntryById(
      widget.calculationId,
      widget.entryId,
    );

    _descriptionController = TextEditingController(
      text: _existingEntry?.description ?? '',
    );
    _amountController = TextEditingController(
      text: _existingEntry != null
          ? AppFormatters.number(_existingEntry!.originalAmount)
          : '',
    );
    _originDate = _existingEntry?.originDate ?? DateTime.now();
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _pickOriginDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _originDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() => _originDate = picked);
    }
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final amount = AppFormatters.parseDouble(_amountController.text);
    if (amount == null || amount <= 0) return;

    final notifier = ref.read(calculationsControllerProvider.notifier);
    final existing = _existingEntry;
    if (existing != null) {
      await notifier.updateEntry(
        widget.calculationId,
        existing.copyWith(
          description: _descriptionController.text.trim(),
          originalAmount: amount,
          originDate: _originDate,
        ),
      );
      if (mounted) {
        AppToastMessages('Nota atualizada.').show(context);
      }
    } else {
      await notifier.addEntry(
        widget.calculationId,
        description: _descriptionController.text.trim(),
        originalAmount: amount,
        originDate: _originDate,
      );
      if (mounted) {
        AppToastMessages('Nota adicionada.').show(context);
      }
    }

    if (mounted) {
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final calculation = ref.watch(
      calculationByIdProvider(widget.calculationId),
    );

    if (calculation == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Nota / Duplicata')),
        body: Center(
          child: AppText.bodyLarge(context, 'Cálculo não encontrado.'),
        ),
      );
    }

    final config = calculation.config;
    final parsedAmount = AppFormatters.parseDouble(_amountController.text) ?? 0;
    final baseDateOnly = DateTime(
      config.baseDate.year,
      config.baseDate.month,
      config.baseDate.day,
    );
    final originDateOnly = DateTime(
      _originDate.year,
      _originDate.month,
      _originDate.day,
    );
    final daysElapsed = math.max(
      0,
      baseDateOnly.difference(originDateOnly).inDays,
    );
    final interestPercent = daysElapsed * config.dailyInterestRate;
    final updatedPreview = parsedAmount * (1 + interestPercent / 100.0);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _existingEntry == null
              ? 'Nova Nota / Duplicata'
              : 'Editar Nota / Duplicata',
        ),
      ),
      body: SingleChildScrollView(
        child: CenterMaxWidth(
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppTextField(
                  'Descrição (opcional)',
                  _descriptionController,
                  hintText: 'Ex: Duplicata 1, Cheque, Nota...',
                  prefixIcon: const Icon(Icons.description_outlined),
                ),
                gap,
                AppTextField(
                  'Valor original (R\$)',
                  _amountController,
                  prefixText: 'R\$ ',
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  onChanged: (_) => setState(() {}),
                  validator: (value) {
                    final parsed = AppFormatters.parseDouble(value ?? '');
                    if (parsed == null || parsed <= 0) {
                      return 'Informe um valor maior que zero';
                    }
                    return null;
                  },
                ),
                gap,
                InkWell(
                  borderRadius: AppDimens.defaultBorder(),
                  onTap: _pickOriginDate,
                  child: InputDecorator(
                    decoration: InputDecoration(
                      labelText: 'Data de vencimento',
                      prefixIcon: const Icon(Icons.calendar_today),
                      suffixIcon: const Icon(Icons.edit_calendar_outlined),
                      border: OutlineInputBorder(
                        borderRadius: AppDimens.defaultBorder(),
                      ),
                    ),
                    child: AppText.bodyLarge(
                      context,
                      AppFormatters.date(_originDate),
                    ),
                  ),
                ),
                gap,
                Card(
                  color: context.colorScheme.secondaryContainer.withValues(
                    alpha: 0.4,
                  ),
                  child: Padding(
                    padding: padDefault,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppText.labelLarge(
                          context,
                          'Prévia até ${AppFormatters.date(config.baseDate)}',
                          bold: true,
                        ),
                        gapS,
                        AppText.bodyMedium(
                          context,
                          '$daysElapsed dias • '
                          '${AppFormatters.percent(interestPercent)} de juros',
                        ),
                        gapS,
                        AppText.titleLarge(
                          context,
                          AppFormatters.currency(updatedPreview),
                          bold: true,
                          color: context.colorScheme.primary,
                        ),
                      ],
                    ),
                  ),
                ),
                gapXL,
                AppButton(
                  labelText: _existingEntry == null
                      ? 'Adicionar nota'
                      : 'Salvar alterações',
                  icon: const Icon(Icons.check),
                  onPressed: _save,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
