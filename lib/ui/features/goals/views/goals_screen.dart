import 'package:material_ui/material_ui.dart';

import '../../../../domain/calculators/finance_calculator.dart';
import '../../../../domain/models/financial_goal.dart';
import '../../../core/app_controller.dart';
import '../../../core/app_theme.dart';
import '../../../core/formatters.dart';
import '../../../core/widgets/currency_picker_button.dart';
import '../../../core/widgets/help_sheet.dart';
import '../../expenses/views/transaction_sheets.dart';
import 'goal_editor_sheet.dart';

/// Ultra-simple Goals & Заначка screen matching Finora v3.0 Obsidian/Cream language.
class GoalsScreen extends StatefulWidget {
  const GoalsScreen({super.key, required this.controller});

  final AppController controller;

  @override
  State<GoalsScreen> createState() => _GoalsScreenState();
}

class _GoalsScreenState extends State<GoalsScreen> {
  bool _editEmergency = false;

  @override
  Widget build(BuildContext context) {
    final c = context.pocket;
    final controller = widget.controller;
    final cur = controller.activeCurrency;
    final plan = controller.plan;
    final settings = controller.settings;
    final emergencyGoal = controller.emergencyGoal;
    final regularGoals = controller.regularGoals;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Цели'),
        actions: [
          CurrencyPickerButton(controller: controller),
          const SizedBox(width: 6),
          IconButton.filledTonal(
            tooltip: 'Новая цель',
            style: IconButton.styleFrom(
              backgroundColor: c.primary,
              foregroundColor: c.onPrimary,
            ),
            onPressed: () =>
                showGoalEditorSheet(context, controller: controller),
            icon: const Icon(Icons.add_rounded, size: 22),
          ),
          const SizedBox(width: 14),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 112),
        children: [
          // 1. Goals List
          if (regularGoals.isEmpty)
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: c.card,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                children: [
                  Icon(Icons.flag_rounded, size: 36, color: c.primary),
                  const SizedBox(height: 10),
                  Text(
                    'Пока нет целей',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Назови, на что хочешь накопить — мы сразу посчитаем сумму в день.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: () => showGoalEditorSheet(
                      context,
                      controller: controller,
                    ),
                    child: const Text('Поставить цель'),
                  ),
                ],
              ),
            )
          else
            for (final goal in regularGoals) ...[
              _GoalTileCard(goal: goal, controller: controller),
              const SizedBox(height: 12),
            ],

          const SizedBox(height: 16),

          // 2. Заначка (optional safety cushion — never forced when empty!)
          Row(
            children: [
              Text(
                'ЗАНАЧКА НА ЧЁРНЫЙ ДЕНЬ',
                style: Theme.of(context).textTheme.labelMedium,
              ),
              const InfoHelpButton(topic: HelpTopic.emergencyFund, size: 17),
            ],
          ),
          const SizedBox(height: 8),
          if (emergencyGoal == null)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: c.card,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Отдельный запас на форс-мажор',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Обычно советуют 3–6 месяцев трат на жизнь. Включай, когда захочешь.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 14),
                  OutlinedButton.icon(
                    onPressed: () => controller.enableEmergencyFund(),
                    icon: const Icon(Icons.shield_outlined, size: 18),
                    label: const Text('Включить заначку'),
                  ),
                ],
              ),
            )
          else
            Material(
              color: c.card,
              borderRadius: BorderRadius.circular(24),
              clipBehavior: Clip.antiAlias,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                  Row(
                    children: [
                      Icon(Icons.shield_outlined, color: c.teal, size: 22),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Заначка',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                      Text(
                        AppFormatters.percent(plan.emergencyProgress),
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: c.teal,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    AppFormatters.money(plan.emergencySaved, cur),
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  Text(
                    plan.emergencyRecommendedTotal > 0
                        ? 'Цель: ${AppFormatters.money(plan.emergencyRecommendedTotal, cur)} (${settings.emergencyMonthsTarget} мес. трат)'
                        : 'Добавь траты на жизнь, чтобы мы посчитали цель автоматически',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(99),
                    child: LinearProgressIndicator(
                      value: plan.emergencyProgress,
                      minHeight: 10,
                      backgroundColor: c.cardTint,
                      color: c.teal,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: c.teal,
                            foregroundColor:
                                Theme.of(context).colorScheme.onSecondary,
                          ),
                          onPressed: () => showDepositSheet(
                            context,
                            controller: controller,
                            goal: emergencyGoal,
                          ),
                          child: const Text('Пополнить'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      OutlinedButton(
                        onPressed: () =>
                            setState(() => _editEmergency = !_editEmergency),
                        child: Text(_editEmergency ? 'Готово' : 'Изменить'),
                      ),
                    ],
                  ),
                  if (_editEmergency) ...[
                    const SizedBox(height: 16),
                    Text(
                      'На сколько месяцев жизни',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: [
                        for (final m in [3, 4, 5, 6])
                          ChoiceChip(
                            label: Text('$m мес.'),
                            selected: settings.emergencyMonthsTarget == m,
                            onSelected: (_) => controller.setEmergencySettings(
                              targetMonths: m,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      value: settings.includeEmergencyInPlan,
                      onChanged: (v) =>
                          controller.setEmergencySettings(includeInPlan: v),
                      title: const Text(
                        'Считать вместе с доходом',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _GoalTileCard extends StatelessWidget {
  const _GoalTileCard({required this.goal, required this.controller});
  final FinancialGoal goal;
  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final c = context.pocket;
    final cur = controller.activeCurrency;
    final saved = controller.convertToActive(goal.savedAmount, goal.currency);
    final target = controller.convertToActive(goal.targetAmount, goal.currency);
    final req = FinanceCalculator.requiredForGoal(
      goal,
      displayCurrency: cur,
      rates: controller.rates,
    );

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      goal.isPrimary ? '${goal.title} · главная' : goal.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    Text(
                      'Осталось ${AppFormatters.daysRu(goal.daysLeft())}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                tooltip: 'Действия',
                icon: Icon(Icons.more_horiz_rounded, color: c.textSecondary),
                onSelected: (v) {
                  if (v == 'edit') {
                    showGoalEditorSheet(
                      context,
                      controller: controller,
                      existing: goal,
                    );
                  } else if (v == 'primary') {
                    controller.setPrimaryGoal(goal.id);
                  } else if (v == 'delete') {
                    controller.deleteGoal(goal.id);
                  }
                },
                itemBuilder: (_) => [
                  const PopupMenuItem(value: 'edit', child: Text('Изменить')),
                  if (!goal.isPrimary)
                    const PopupMenuItem(
                      value: 'primary',
                      child: Text('Сделать главной'),
                    ),
                  PopupMenuItem(
                    value: 'delete',
                    child: Text('Удалить', style: TextStyle(color: c.danger)),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Flexible(
                child: Text(
                  AppFormatters.money(saved, cur),
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'из ${AppFormatters.moneyCompact(target, cur)}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: goal.progress,
              minHeight: 10,
              backgroundColor: c.cardTint,
              color: c.primary,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Text(
                  '${AppFormatters.money(req.daily, cur)} в день · ${AppFormatters.moneyCompact(req.monthly, cur)}/мес',
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
              const SizedBox(width: 8),
              FilledButton.tonal(
                style: FilledButton.styleFrom(
                  backgroundColor: c.primaryContainer,
                  foregroundColor: c.primary,
                  minimumSize: const Size(44, 40),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  shape: const StadiumBorder(),
                ),
                onPressed: () => showDepositSheet(
                  context,
                  controller: controller,
                  goal: goal,
                ),
                child: const Text('+ Внести'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
