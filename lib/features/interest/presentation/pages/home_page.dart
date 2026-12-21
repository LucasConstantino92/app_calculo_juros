// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:juros_app/core/router/app_router.dart';
import 'package:juros_app/core/utils/formatters.dart';
import 'package:juros_app/features/interest/domain/interest_calculator.dart';
import 'package:juros_app/features/interest/domain/models/saved_calculation.dart';
import 'package:juros_app/features/interest/presentation/controllers/interest_controller.dart';
import 'package:lm_core/lm_core.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  Future<void> _showCreateDialog(BuildContext context, WidgetRef ref) async {
    final name = await showCalculationNameDialog(
      context,
      title: 'Novo cálculo',
      confirmLabel: 'Criar',
    );
    if (name == null || !context.mounted) return;

    final created = await ref
        .read(calculationsControllerProvider.notifier)
        .createCalculation(name);

    if (context.mounted) {
      CalculationDetailRoute(calculationId: created.id).push(context);
    }
  }

  Future<void> _showRenameDialog(
    BuildContext context,
    WidgetRef ref,
    SavedCalculation calc,
  ) async {
    final name = await showCalculationNameDialog(
      context,
      title: 'Renomear cálculo',
      initialValue: calc.name,
      confirmLabel: 'Salvar',
    );
    if (name == null || !context.mounted) return;

    await ref
        .read(calculationsControllerProvider.notifier)
        .renameCalculation(calc.id, name);

    if (context.mounted) {
      AppToastMessages('Nome atualizado.').show(context);
    }
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    SavedCalculation calc,
  ) async {
    final confirmed = await AppDialog(
      title: 'Excluir cálculo?',
      content: 'Deseja excluir "${calc.name}" e todos os seus lançamentos?',
      defaultActionText: 'Excluir',
      cancelActionText: 'Cancelar',
    ).showAlertDialog(context);

    if (confirmed == true && context.mounted) {
      await ref
          .read(calculationsControllerProvider.notifier)
          .deleteCalculation(calc.id);
      if (context.mounted) {
        AppToastMessages('Cálculo excluído.').show(context);
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final calculationsAsync = ref.watch(calculationsControllerProvider);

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
      ),
      body: calculationsAsync.when(
        loading: () => const Center(child: AppLoading()),
        error: (error, _) => Center(
          child: Padding(
            padding: padDefault,
            child: AppText.bodyLarge(
              context,
              'Não foi possível carregar os cálculos salvos.',
              textAlign: TextAlign.center,
            ),
          ),
        ),
        data: (calculations) {
          if (calculations.isEmpty) {
            return Center(
              child: SingleChildScrollView(
                child: CenterMaxWidth(
                  child: Card(
                    child: Padding(
                      padding: padDefault,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.calculate_outlined,
                            size: 56,
                            color: context.colorScheme.primary,
                          ),
                          gap,
                          AppText.titleLarge(
                            context,
                            'Nenhum cálculo salvo ainda',
                            bold: true,
                            textAlign: TextAlign.center,
                          ),
                          gapS,
                          AppText.bodyMedium(
                            context,
                            'Crie um cálculo com um nome para identificar '
                            '(ex.: Cliente 1, Meu carro). Tudo fica salvo '
                            'automaticamente neste aparelho.',
                            textAlign: TextAlign.center,
                            color: context.colorScheme.onSurfaceVariant,
                          ),
                          gapXL,
                          AppButton(
                            labelText: 'Novo cálculo',
                            icon: const Icon(Icons.add),
                            onPressed: () => _showCreateDialog(context, ref),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          }

          return SingleChildScrollView(
            child: CenterMaxWidth(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: AppText.titleLarge(
                          context,
                          'Meus cálculos (${calculations.length})',
                          bold: true,
                        ),
                      ),
                      AppButton(
                        labelText: 'Novo',
                        icon: const Icon(Icons.add),
                        onPressed: () => _showCreateDialog(context, ref),
                      ),
                    ],
                  ),
                  gap,
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: calculations.length,
                    separatorBuilder: (_, _) => gapM,
                    itemBuilder: (context, index) {
                      final calc = calculations[index];
                      return _CalculationCard(
                        calculation: calc,
                        onTap: () =>
                            CalculationDetailRoute(calculationId: calc.id)
                                .push(context),
                        onRename: () => _showRenameDialog(context, ref, calc),
                        onDelete: () => _confirmDelete(context, ref, calc),
                      );
                    },
                  ),
                  gapXL,
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _CalculationCard extends StatelessWidget {
  const _CalculationCard({
    required this.calculation,
    required this.onTap,
    required this.onRename,
    required this.onDelete,
  });

  final SavedCalculation calculation;
  final VoidCallback onTap;
  final VoidCallback onRename;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final result = InterestCalculator.calculate(
      calculation.config,
      calculation.entries,
    );

    final entriesLabel = calculation.entries.length == 1
        ? '1 lançamento'
        : '${calculation.entries.length} lançamentos';
    final installmentsLabel = result.installments.isEmpty
        ? 'Sem parcelas'
        : '${result.installments.length}x';

    return Card(
      child: InkWell(
        borderRadius: AppDimens.defaultBorder(),
        onTap: onTap,
        child: Padding(
          padding: padDefault,
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText.titleMedium(context, calculation.name),
                    gapS,
                    AppText.bodySmall(
                      context,
                      'Base: ${AppFormatters.date(calculation.config.baseDate)} • '
                      '$entriesLabel • $installmentsLabel',
                      color: context.colorScheme.onSurfaceVariant,
                    ),
                    gapS,
                    AppText.titleLarge(
                      context,
                      AppFormatters.currency(result.totalUpdatedAtBaseDate),
                      bold: true,
                      color: context.colorScheme.primary,
                    ),
                  ],
                ),
              ),
              Column(
                children: [
                  IconButton(
                    onPressed: onRename,
                    icon: const Icon(Icons.edit_outlined),
                    tooltip: 'Renomear',
                  ),
                  IconButton(
                    onPressed: onDelete,
                    icon: const Icon(Icons.delete_outline),
                    tooltip: 'Excluir',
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

Future<String?> showCalculationNameDialog(
  BuildContext context, {
  required String title,
  required String confirmLabel,
  String initialValue = '',
}) async {
  final controller = TextEditingController(text: initialValue);
  final formKey = GlobalKey<FormState>();

  final result = await showDialog<String>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        title: Text(title),
        content: Form(
          key: formKey,
          child: AppTextField(
            'Nome do cálculo',
            controller,
            hintText: 'Ex.: Cliente 1, Meu carro...',
            autofocus: true,
            textInputAction: TextInputAction.done,
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Digite um nome para identificar o cálculo';
              }
              return null;
            },
            onFieldSubmitted: (_) {
              if (formKey.currentState?.validate() ?? false) {
                Navigator.of(dialogContext).pop(controller.text.trim());
              }
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState?.validate() ?? false) {
                Navigator.of(dialogContext).pop(controller.text.trim());
              }
            },
            child: Text(confirmLabel),
          ),
        ],
      );
    },
  );

  controller.dispose();
  return result;
}
