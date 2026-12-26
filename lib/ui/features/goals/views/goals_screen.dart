import 'package:material_ui/material_ui.dart';

import '../../../../domain/calculators/finance_calculator.dart';
import '../../../../domain/models/financial_goal.dart';
import '../../../core/app_controller.dart';
import '../../../core/app_theme.dart';
import '../../../core/formatters.dart';
import '../../../core/widgets/currency_chip_bar.dart';
import '../../expenses/views/transaction_sheets.dart';
import 'goal_editor_sheet.dart';

class GoalsScreen extends StatelessWidget {
  const GoalsScreen({super.key, required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final c = context.pocket;
    final cur = controller.activeCurrency;
    final plan = controller.plan;
    final settings = controller.settings;
    final emergencyGoal = controller.emergencyGoal;
    final regularGoals = controller.regularGoals;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Цели и резерв'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                minimumSize: const Size(48, 42),
                padding: const EdgeInsets.symmetric(horizontal: 14),
              ),
              onPressed: () =>
                  showGoalEditorSheet(context, controller: controller),
              icon: const Icon(Icons.add_rounded, size: 20),
              label: const Text('Новая'),
            ),
          ),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(top: 4, bottom: 12),
              child: CurrencyChipBar(
                selected: cur,
                onSelected: controller.setActiveDisplayCurrency,
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
            sliver: SliverList.list(
              children: [
                // Dedicated Emergency Fund Card («На чёрный день»)
                if (emergencyGoal != null) ...[
                  Material(
                    color: c.card,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                      side: BorderSide(
                        color: c.teal.withValues(alpha: 0.45),
                        width: 1.5,
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(11),
                              decoration: BoxDecoration(
                                color: c.tealContainer,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Icon(
                                Icons.shield_rounded,
                                color: c.teal,
                                size: 26,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Резервный фонд',
                                    style:
                                        Theme.of(context).textTheme.titleLarge,
                                  ),
                                  Text(
                                    '«На чёрный день» • ${settings.emergencyMonthsTarget} мес. расходов',
                                    style:
                                        Theme.of(context).textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              AppFormatters.percent(plan.emergencyProgress),
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                                color: c.teal,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Text(
                              AppFormatters.money(plan.emergencySaved, cur),
                              style: TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.w800,
                                color: c.textPrimary,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                'из ${AppFormatters.money(plan.emergencyRecommendedTotal, cur)}',
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(
                            value: plan.emergencyProgress,
                            minHeight: 11,
                            backgroundColor: c.cardTint,
                            color: c.teal,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Рекомендуемый размер (месяцев расходов):',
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
                          'Срок наполнения подушки:',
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
                        const SizedBox(height: 12),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          value: settings.includeEmergencyInPlan,
                          onChanged: (val) => controller.setEmergencySettings(
                            includeInPlan: val,
                          ),
                          title: const Text(
                            'Учитывать резерв в общем плане',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          subtitle: Text(
                            'Совет: откладывать ${AppFormatters.money(plan.emergencyMonthlySuggested, cur)} в месяц',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: c.tealContainer,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Как резерв влияет на цель и доход',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  color: c.teal,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Без резерва: ${AppFormatters.money(plan.totalGrossNeededMonthlyWithoutEmergency, cur)}/мес до налога.\n'
                                'С резервом: ${AppFormatters.money(plan.totalGrossNeededMonthly, cur)}/мес '
                                '${plan.emergencyExtraGrossMonthly > 0 ? "(+${AppFormatters.money(plan.emergencyExtraGrossMonthly, cur)})" : ""}.\n'
                                '${plan.emergencyDelayDaysOnPrimary > 0 ? "Если не увеличивать доход, основная цель сдвинется примерно на ${AppFormatters.daysRu(plan.emergencyDelayDaysOnPrimary)}." : "Резерв уже закрыт или не замедляет основную цель!"}',
                                style: TextStyle(
                                  fontSize: 14,
                                  height: 1.4,
                                  color: c.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: FilledButton.icon(
                                style: FilledButton.styleFrom(
                                  backgroundColor: c.warmAccent,
                                  foregroundColor: c.onWarmAccent,
                                ),
                                onPressed: () => showDepositSheet(
                                  context,
                                  controller: controller,
                                  goal: emergencyGoal,
                                ),
                                icon: const Icon(Icons.add_rounded),
                                label: const Text('Пополнить резерв'),
                              ),
                            ),
                            const SizedBox(width: 8),
                            IconButton.outlined(
                              tooltip: 'Скорректировать резерв',
                              style: IconButton.styleFrom(
                                minimumSize: const Size(52, 52),
                              ),
                              onPressed: () => showDepositSheet(
                                context,
                                controller: controller,
                                goal: emergencyGoal,
                                initialWithdraw: true,
                              ),
                              icon: const Icon(Icons.tune_rounded),
                            ),
                          ],
                        ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                ],

                // All personal financial goals section
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Мои цели (${regularGoals.length})',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                    Text(
                      'Всего: ${AppFormatters.moneyCompact(plan.totalSavedInGoals, cur)}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                if (regularGoals.isEmpty)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        children: [
                          Icon(
                            Icons.flag_circle_rounded,
                            size: 48,
                            color: c.primary,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Пока нет ни одной цели',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Поставьте цель (например, «2 000 000 ₽ на квартиру за 12 месяцев»), и мы спокойно рассчитаем план.',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 16),
                          FilledButton.icon(
                            onPressed: () => showGoalEditorSheet(
                              context,
                              controller: controller,
                            ),
                            icon: const Icon(Icons.add_rounded),
                            label: const Text('Создать первую цель'),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  for (final goal in regularGoals) ...[
                    _GoalCard(
                      goal: goal,
                      controller: controller,
                    ),
                    const SizedBox(height: 12),
                  ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GoalCard extends StatelessWidget {
  const _GoalCard({
    required this.goal,
    required this.controller,
  });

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
    final accent = Color(goal.colorValue);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(goal.iconKey.icon, color: accent, size: 24),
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
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: c.primaryContainer,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                'Основная',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: c.primary,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      Text(
                        'До ${AppFormatters.date(goal.deadline)} • ${AppFormatters.daysRu(goal.daysLeft())}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  tooltip: 'Действия с целью',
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
                    const PopupMenuItem(
                      value: 'edit',
                      child: ListTile(
                        leading: Icon(Icons.edit_rounded),
                        title: Text('Изменить'),
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                    if (!goal.isPrimary)
                      const PopupMenuItem(
                        value: 'primary',
                        child: ListTile(
                          leading: Icon(Icons.star_rounded),
                          title: Text('Сделать основной'),
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                    PopupMenuItem(
                      value: 'delete',
                      child: ListTile(
                        leading:
                            Icon(Icons.delete_outline_rounded, color: c.danger),
                        title: Text(
                          'Удалить',
                          style: TextStyle(color: c.danger),
                        ),
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  AppFormatters.money(saved, cur),
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: c.textPrimary,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                Text(
                  '${AppFormatters.percent(goal.progress)} из ${AppFormatters.moneyCompact(target, cur)}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: goal.progress,
                minHeight: 10,
                backgroundColor: c.cardTint,
                color: goal.isCompleted ? c.success : accent,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: c.cardTint,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _GoalRateItem(
                      label: 'В месяц',
                      value: AppFormatters.moneyCompact(req.monthly, cur),
                    ),
                  ),
                  Expanded(
                    child: _GoalRateItem(
                      label: 'В неделю',
                      value: AppFormatters.moneyCompact(req.weekly, cur),
                    ),
                  ),
                  Expanded(
                    child: _GoalRateItem(
                      label: 'В день',
                      value: AppFormatters.money(req.daily, cur),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor:
                          goal.isPrimary ? c.warmAccent : c.primary,
                      foregroundColor: goal.isPrimary
                          ? c.onWarmAccent
                          : Theme.of(context).colorScheme.onPrimary,
                    ),
                    onPressed: () => showDepositSheet(
                      context,
                      controller: controller,
                      goal: goal,
                    ),
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Пополнить'),
                  ),
                ),
                const SizedBox(width: 8),
                OutlinedButton(
                  onPressed: () => showGoalEditorSheet(
                    context,
                    controller: controller,
                    existing: goal,
                  ),
                  child: const Text('Изменить'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _GoalRateItem extends StatelessWidget {
  const _GoalRateItem({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 2),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ],
    );
  }
}
