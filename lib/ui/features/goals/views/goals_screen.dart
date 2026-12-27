import 'package:material_ui/material_ui.dart';

import '../../../../domain/calculators/finance_calculator.dart';
import '../../../../domain/models/financial_goal.dart';
import '../../../core/app_controller.dart';
import '../../../core/app_theme.dart';
import '../../../core/formatters.dart';
import '../../../core/widgets/currency_picker_button.dart';
import '../../../core/widgets/help_sheet.dart';
import '../../expenses/views/transaction_sheets.dart';
import 'emergency_editor_sheet.dart';
import 'goal_editor_sheet.dart';
import 'what_if_sheet.dart';

/// Compact Goals & Заначка screen with plain-language guidance matching Home.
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
        title: const Text('Цели'),
        actions: [
          CurrencyPickerButton(controller: controller),
          const SizedBox(width: 6),
          IconButton.filledTonal(
            tooltip: 'Новая цель',
            style: IconButton.styleFrom(
              backgroundColor: c.primary,
              foregroundColor: c.onPrimary,
              minimumSize: const Size(38, 38),
            ),
            onPressed: () =>
                showGoalEditorSheet(context, controller: controller),
            icon: const Icon(Icons.add_rounded, size: 20),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
        children: [
          // Plain 1-line helper so anyone instantly understands this tab.
          Text(
            'Сюда добавляй вещи и мечты, на которые копишь. Сразу видно, сколько откладывать в день.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 14),

          if (regularGoals.isEmpty)
            Material(
              color: c.card,
              borderRadius: BorderRadius.circular(20),
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Целей пока нет',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 12),
                    const _SimpleStepLine(
                      '1',
                      'Назови вещь (например, телефон или авто)',
                    ),
                    const SizedBox(height: 8),
                    const _SimpleStepLine('2', 'Укажи цену и за сколько месяцев'),
                    const SizedBox(height: 8),
                    const _SimpleStepLine(
                      '3',
                      'Получи сумму в день и отслеживай прогресс',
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
              ),
            )
          else
            for (final goal in regularGoals) ...[
              _GoalTileCard(goal: goal, controller: controller),
              const SizedBox(height: 10),
            ],

          const SizedBox(height: 16),

          // Golden Emergency Fund («Заначка / Подушка») section
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: c.goldBar,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'ЗАНАЧКА НА ЧЁРНЫЙ ДЕНЬ',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelMedium,
                ),
              ),
              const InfoHelpButton(topic: HelpTopic.emergencyFund, size: 17),
            ],
          ),
          const SizedBox(height: 6),
          if (emergencyGoal == null)
            Material(
              color: c.card,
              borderRadius: BorderRadius.circular(20),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: c.goldContainer,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.shield_outlined,
                            color: c.gold,
                            size: 18,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Подушка безопасности',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Отдельная копилка с любой нужной суммой или авторасчётом на 3–6 месяцев жизни.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 12),
                    FilledButton.tonalIcon(
                      style: FilledButton.styleFrom(
                        backgroundColor: c.goldContainer,
                        foregroundColor: c.gold,
                        minimumSize: const Size(0, 44),
                      ),
                      onPressed: () => controller.enableEmergencyFund(),
                      icon: const Icon(Icons.shield_rounded, size: 18),
                      label: const Text('Включить заначку'),
                    ),
                  ],
                ),
              ),
            )
          else
            Material(
              color: c.card,
              borderRadius: BorderRadius.circular(20),
              clipBehavior: Clip.antiAlias,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: c.goldContainer,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.shield_rounded,
                            color: c.gold,
                            size: 18,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Заначка',
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                              Text(
                                settings.emergencyUseCustomTarget
                                    ? 'Своя сумма подушки'
                                    : '${settings.emergencyMonthsTarget} мес. трат',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: c.goldContainer,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Text(
                            AppFormatters.percent(plan.emergencyProgress),
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: c.gold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () => showEmergencyEditorSheet(
                        context,
                        controller: controller,
                        emergencyGoal: emergencyGoal,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Text(
                                AppFormatters.money(plan.emergencySaved, cur),
                                style: Theme.of(context).textTheme.headlineMedium,
                              ),
                            ),
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    plan.emergencyRecommendedTotal > 0
                                        ? 'Цель: ${AppFormatters.money(plan.emergencyRecommendedTotal, cur)}'
                                        : 'Нажми, чтобы задать сумму подушки',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: Theme.of(context).textTheme.bodySmall,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Icon(
                                  Icons.edit_outlined,
                                  size: 14,
                                  color: c.gold,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(99),
                      child: LinearProgressIndicator(
                        value: plan.emergencyProgress,
                        minHeight: 8,
                        backgroundColor: c.cardTint,
                        color: c.goldBar,
                      ),
                    ),
                    if (plan.emergencyMonthlySuggested > 0 &&
                        settings.includeEmergencyInPlan) ...[
                      const SizedBox(height: 6),
                      Text(
                        'В плане: ${AppFormatters.money(plan.emergencyMonthlySuggested, cur)}/мес (${settings.emergencyPlanMonths} мес)',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: c.goldBar,
                              foregroundColor: c.onGold,
                              minimumSize: const Size(0, 44),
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
                        OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(0, 44),
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                          ),
                          onPressed: () => showEmergencyEditorSheet(
                            context,
                            controller: controller,
                            emergencyGoal: emergencyGoal,
                          ),
                          icon: const Icon(Icons.tune_rounded, size: 17),
                          label: const Text('Сумма'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _SimpleStepLine extends StatelessWidget {
  const _SimpleStepLine(this.num, this.text);
  final String num;
  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.pocket;
    return Row(
      children: [
        Container(
          width: 24,
          height: 24,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: c.cardTint,
            shape: BoxShape.circle,
          ),
          child: Text(
            num,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: c.primary,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(text, style: Theme.of(context).textTheme.bodySmall),
        ),
      ],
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

    return Material(
      color: c.card,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: goal.isPrimary ? c.primaryContainer : c.cardTint,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    goal.iconKey.icon,
                    size: 18,
                    color: goal.isPrimary ? c.primary : c.textSecondary,
                  ),
                ),
                const SizedBox(width: 10),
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
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: c.primaryContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    AppFormatters.percent(goal.progress),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: c.primary,
                    ),
                  ),
                ),
                PopupMenuButton<String>(
                  tooltip: 'Действия',
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                  icon: Icon(Icons.more_horiz_rounded, color: c.textSecondary),
                  onSelected: (v) {
                    if (v == 'edit') {
                      showGoalEditorSheet(
                        context,
                        controller: controller,
                        existing: goal,
                      );
                    } else if (v == 'whatif') {
                      showWhatIfGoalSheet(
                        context,
                        controller: controller,
                        goal: goal,
                      );
                    } else if (v == 'primary') {
                      controller.setPrimaryGoal(goal.id);
                    } else if (v == 'delete') {
                      controller.deleteGoal(goal.id);
                    }
                  },
                  itemBuilder: (_) => [
                    const PopupMenuItem(value: 'edit', child: Text('Изменить')),
                    const PopupMenuItem(
                      value: 'whatif',
                      child: Text('Что если ускорить?'),
                    ),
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
            const SizedBox(height: 10),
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
                Flexible(
                  child: Text(
                    'из ${AppFormatters.moneyCompact(target, cur)}',
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: LinearProgressIndicator(
                value: goal.progress,
                minHeight: 8,
                backgroundColor: c.cardTint,
                color: c.primary,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${AppFormatters.money(req.daily, cur)}/день · ${AppFormatters.moneyCompact(req.monthly, cur)}/мес',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
                IconButton(
                  tooltip: 'Что если ускорить?',
                  visualDensity: VisualDensity.compact,
                  style: IconButton.styleFrom(
                    backgroundColor: c.goldContainer,
                    foregroundColor: c.gold,
                    minimumSize: const Size(34, 34),
                  ),
                  onPressed: () => showWhatIfGoalSheet(
                    context,
                    controller: controller,
                    goal: goal,
                  ),
                  icon: const Icon(Icons.auto_awesome_rounded, size: 17),
                ),
                const SizedBox(width: 6),
                FilledButton.tonal(
                  style: FilledButton.styleFrom(
                    backgroundColor: c.primaryContainer,
                    foregroundColor: c.primary,
                    minimumSize: const Size(40, 36),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    shape: const StadiumBorder(),
                  ),
                  onPressed: () => showDepositSheet(
                    context,
                    controller: controller,
                    goal: goal,
                  ),
                  child: const Text('+ Внести', style: TextStyle(fontSize: 13)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
