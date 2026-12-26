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

/// Calm, classic Goals & Emergency Fund screen with progressive disclosure.
class GoalsScreen extends StatefulWidget {
  const GoalsScreen({super.key, required this.controller});

  final AppController controller;

  @override
  State<GoalsScreen> createState() => _GoalsScreenState();
}

class _GoalsScreenState extends State<GoalsScreen> {
  bool _expandEmergencyConfig = false;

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
          IconButton(
            tooltip: 'Добавить цель',
            icon: Icon(Icons.add_rounded, color: c.primary),
            onPressed: () =>
                showGoalEditorSheet(context, controller: controller),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          // 1. Emergency Fund (clean card with expandable config)
          if (emergencyGoal != null) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 0, 4, 6),
              child: Row(
                children: [
                  Text(
                    'РЕЗЕРВНЫЙ ФОНД',
                    style: Theme.of(context).textTheme.labelMedium,
                  ),
                  const InfoHelpButton(
                    topic: HelpTopic.emergencyFund,
                    size: 16,
                  ),
                ],
              ),
            ),
            Card(
              clipBehavior: Clip.antiAlias,
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.shield_outlined, color: c.teal, size: 22),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'На чёрный день',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                        Text(
                          AppFormatters.percent(plan.emergencyProgress),
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: c.teal,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      AppFormatters.money(plan.emergencySaved, cur),
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    Text(
                      'из ${AppFormatters.money(plan.emergencyRecommendedTotal, cur)} (${settings.emergencyMonthsTarget} мес. расходов)',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: plan.emergencyProgress,
                        minHeight: 6,
                        backgroundColor: c.cardTint,
                        color: c.teal,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      plan.emergencyDelayDaysOnPrimary > 0
                          ? 'Рекомендуется +${AppFormatters.moneyCompact(plan.emergencyMonthlySuggested, cur)}/мес. (сдвиг цели ≈ ${AppFormatters.daysRu(plan.emergencyDelayDaysOnPrimary)}, если не повышать доход).'
                          : 'Совет: +${AppFormatters.moneyCompact(plan.emergencyMonthlySuggested, cur)}/мес.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton(
                            onPressed: () => showDepositSheet(
                              context,
                              controller: controller,
                              goal: emergencyGoal,
                            ),
                            child: const Text('Пополнить резерв'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        OutlinedButton(
                          onPressed: () => setState(
                            () => _expandEmergencyConfig =
                                !_expandEmergencyConfig,
                          ),
                          child: Text(
                            _expandEmergencyConfig ? 'Готово' : 'Настроить',
                          ),
                        ),
                      ],
                    ),
                    if (_expandEmergencyConfig) ...[
                      const SizedBox(height: 14),
                      Divider(height: 1, color: c.border),
                      const SizedBox(height: 12),
                      Text(
                        'Размер подушки (месяцев расходов)',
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
                              onSelected: (_) =>
                                  controller.setEmergencySettings(
                                targetMonths: m,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Срок накопления',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: [
                          for (final m in [6, 12, 18, 24])
                            ChoiceChip(
                              label: Text('$m мес.'),
                              selected: settings.emergencyPlanMonths == m,
                              onSelected: (_) =>
                                  controller.setEmergencySettings(
                                planMonths: m,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        value: settings.includeEmergencyInPlan,
                        onChanged: (val) => controller.setEmergencySettings(
                          includeInPlan: val,
                        ),
                        title: const Text(
                          'Учитывать в плане дохода',
                          style: TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 22),
          ],

          // 2. All Regular Goals
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 6),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'МОИ ЦЕЛИ (${regularGoals.length})',
                    style: Theme.of(context).textTheme.labelMedium,
                  ),
                ),
                InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () =>
                      showGoalEditorSheet(context, controller: controller),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 2,
                    ),
                    child: Text(
                      '+ Новая цель',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: c.primary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          if (regularGoals.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Text(
                      'Целей пока нет',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Добавьте цель с суммой и сроком, чтобы увидеть ежемесячный план.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 14),
                    FilledButton(
                      onPressed: () => showGoalEditorSheet(
                        context,
                        controller: controller,
                      ),
                      child: const Text('Создать цель'),
                    ),
                  ],
                ),
              ),
            )
          else
            Card(
              child: Column(
                children: [
                  for (int i = 0; i < regularGoals.length; i++) ...[
                    _ClassicGoalRow(
                      goal: regularGoals[i],
                      controller: controller,
                    ),
                    if (i < regularGoals.length - 1)
                      Divider(height: 1, color: c.border),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _ClassicGoalRow extends StatelessWidget {
  const _ClassicGoalRow({required this.goal, required this.controller});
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

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: c.cardTint,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  goal.iconKey.icon,
                  color: goal.isPrimary ? c.primary : c.textSecondary,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            goal.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                        if (goal.isPrimary) ...[
                          const SizedBox(width: 6),
                          Text(
                            '· основная',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: c.primary,
                            ),
                          ),
                        ],
                      ],
                    ),
                    Text(
                      'До ${AppFormatters.date(goal.deadline)} · ${AppFormatters.daysRu(goal.daysLeft())}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                tooltip: 'Действия с целью',
                icon: Icon(Icons.more_horiz_rounded, color: c.textSecondary),
                onSelected: (value) {
                  if (value == 'edit') {
                    showGoalEditorSheet(
                      context,
                      controller: controller,
                      existing: goal,
                    );
                  } else if (value == 'primary') {
                    controller.setPrimaryGoal(goal.id);
                  } else if (value == 'delete') {
                    controller.deleteGoal(goal.id);
                  }
                },
                itemBuilder: (_) => [
                  const PopupMenuItem(value: 'edit', child: Text('Изменить')),
                  if (!goal.isPrimary)
                    const PopupMenuItem(
                      value: 'primary',
                      child: Text('Сделать основной'),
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  AppFormatters.money(saved, cur),
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: c.textPrimary,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  '${AppFormatters.percent(goal.progress)} из ${AppFormatters.moneyCompact(target, cur)}',
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: goal.progress,
              minHeight: 5,
              backgroundColor: c.cardTint,
              color: goal.isCompleted ? c.success : c.primary,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text(
                  '${AppFormatters.moneyCompact(req.monthly, cur)}/мес · ${AppFormatters.money(req.daily, cur)}/день',
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
              const SizedBox(width: 8),
              TextButton(
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                ),
                onPressed: () => showDepositSheet(
                  context,
                  controller: controller,
                  goal: goal,
                ),
                child: const Text('Пополнить'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
