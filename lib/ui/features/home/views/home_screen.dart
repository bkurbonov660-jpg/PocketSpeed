import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/finance_transaction.dart';
import '../../../core/app_controller.dart';
import '../../../core/app_theme.dart';
import '../../../core/formatters.dart';
import '../../../core/widgets/currency_picker_button.dart';
import '../../../core/widgets/help_sheet.dart';
import '../../expenses/views/transaction_sheets.dart';
import '../../goals/views/goal_editor_sheet.dart';
import '../../goals/views/what_if_sheet.dart';
import '../../help/views/faq_screen.dart';
import '../../help/views/guide_screen.dart';

/// Ultra-simple, compact Home screen («План») with zero demo mode and clear hierarchy.
class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.controller,
    required this.onNavigateTab,
  });

  final AppController controller;
  final ValueChanged<int> onNavigateTab;

  @override
  Widget build(BuildContext context) {
    final c = context.pocket;
    final primaryGoal = controller.primaryGoal;
    final hasCustomEmergency = controller.emergencyGoal != null &&
        controller.settings.emergencyUseCustomTarget;
    final hasAnyData = primaryGoal != null ||
        controller.recurringExpenses.isNotEmpty ||
        hasCustomEmergency;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(
                'assets/images/finora_icon.png',
                width: 26,
                height: 26,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 8),
            const Text('Finora'),
          ],
        ),
        actions: [
          CurrencyPickerButton(controller: controller),
          IconButton(
            tooltip: 'Подсказки и FAQ',
            icon: Icon(Icons.help_outline_rounded, color: c.textSecondary),
            onPressed: () => showQuickOverviewSheet(
              context,
              onOpenGuide: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const GuideScreen()),
              ),
              onOpenFaq: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const FaqScreen()),
              ),
            ),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: RefreshIndicator(
        color: c.primary,
        onRefresh: () => controller.refreshRates(userInitiated: true),
        child: hasAnyData
            ? _ActivePlanBody(
                controller: controller,
                onNavigateTab: onNavigateTab,
              )
            : _CleanWelcomeBody(controller: controller),
      ),
    );
  }
}

class _CleanWelcomeBody extends StatelessWidget {
  const _CleanWelcomeBody({required this.controller});
  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final c = context.pocket;
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 28),
      children: [
        Text(
          'Посчитаем,\nсколько копить',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.9,
            height: 1.1,
            color: c.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Без таблиц и сложных терминов — одна понятная цифра в день.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 22),
        const _WelcomeStep(
          num: '1',
          title: 'Назови мечту',
          subtitle: 'Телефон, машина, поездка или квартира',
        ),
        const SizedBox(height: 14),
        const _WelcomeStep(
          num: '2',
          title: 'Укажи траты на жизнь',
          subtitle: 'Примерно — еда, жильё, проезд',
        ),
        const SizedBox(height: 14),
        const _WelcomeStep(
          num: '3',
          title: 'Увидь план в день',
          subtitle: 'Сколько откладывать и сколько зарабатывать',
        ),
        const SizedBox(height: 26),
        FilledButton.icon(
          style: FilledButton.styleFrom(
            minimumSize: const Size(double.infinity, 50),
          ),
          onPressed: () => showGoalEditorSheet(context, controller: controller),
          icon: const Icon(Icons.add_rounded, size: 20),
          label: const Text('Поставить первую цель'),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(double.infinity, 46),
          ),
          onPressed: () => showExpenseEditorSheet(
            context,
            controller: controller,
            defaultRecurring: true,
          ),
          icon: const Icon(Icons.receipt_long_rounded, size: 18),
          label: const Text('Добавить траты на жизнь'),
        ),
      ],
    );
  }
}

class _WelcomeStep extends StatelessWidget {
  const _WelcomeStep({
    required this.num,
    required this.title,
    required this.subtitle,
  });

  final String num;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final c = context.pocket;
    return Row(
      children: [
        Container(
          width: 32,
          height: 32,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: c.cardTint,
            shape: BoxShape.circle,
          ),
          child: Text(
            num,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: c.primary,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.titleMedium),
              Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
      ],
    );
  }
}

class _ActivePlanBody extends StatelessWidget {
  const _ActivePlanBody({
    required this.controller,
    required this.onNavigateTab,
  });

  final AppController controller;
  final ValueChanged<int> onNavigateTab;

  void _showSimpleBreakdown(BuildContext context) {
    final c = context.pocket;
    final plan = controller.plan;
    final cur = controller.activeCurrency;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: c.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(18, 2, 18, 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Как посчитали цифру',
                    style: Theme.of(ctx).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Сложили мечту, траты на жизнь, подушку и налог.',
                    style: Theme.of(ctx).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 12),
                  _BreakdownItem(
                    label: 'На мечту',
                    value:
                        '${AppFormatters.money(plan.goalsMonthlyTotal, cur)}/мес',
                    dotColor: c.primary,
                  ),
                  _BreakdownItem(
                    label: 'На жизнь',
                    value:
                        '${AppFormatters.money(plan.recurringExpensesMonthly, cur)}/мес',
                    dotColor: c.teal,
                  ),
                  if (plan.emergencyIncludedMonthly > 0)
                    _BreakdownItem(
                      label: 'В заначку',
                      value:
                          '${AppFormatters.money(plan.emergencyIncludedMonthly, cur)}/мес',
                      dotColor: c.goldBar,
                    ),
                  if (plan.taxRate > 0)
                    _BreakdownItem(
                      label: 'Налог (${(plan.taxRate * 100).round()}%)',
                      value:
                          '${AppFormatters.money(plan.taxAmountMonthly, cur)}/мес',
                      dotColor: c.warmAccent,
                    ),
                  const SizedBox(height: 8),
                  Divider(color: c.border),
                  const SizedBox(height: 8),
                  _BreakdownItem(
                    label: 'Всего в месяц',
                    value:
                        AppFormatters.money(plan.totalGrossNeededMonthly, cur),
                    bold: true,
                    highlight: c.primary,
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              18,
              10,
              18,
              sheetBottomPadding(ctx, min: 20),
            ),
            child: FilledButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Понятно'),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.pocket;
    final plan = controller.plan;
    final cur = controller.activeCurrency;
    final primaryGoal = controller.primaryGoal;
    final emergencyGoal = controller.emergencyGoal;
    final settings = controller.settings;
    final allocatedExpenses = controller.expensesAllocatedThisMonth;

    final saved = primaryGoal == null
        ? 0.0
        : controller.convertToActive(
            primaryGoal.savedAmount,
            primaryGoal.currency,
          );
    final target = primaryGoal == null
        ? 0.0
        : controller.convertToActive(
            primaryGoal.targetAmount,
            primaryGoal.currency,
          );
    final progress = primaryGoal?.progress ?? 0.0;
    final dailyGoalQuota = plan.primaryGoalRequiredDaily;
    final savedToday =
        primaryGoal == null ? 0.0 : controller.savedTodayOnGoal(primaryGoal.id);
    final todayRemaining =
        (dailyGoalQuota - savedToday).clamp(0.0, double.infinity);
    final todayProgress = dailyGoalQuota > 0
        ? (savedToday / dailyGoalQuota).clamp(0.0, 1.0)
        : 0.0;
    final poolCovered = plan.recurringExpensesMonthly > 0 &&
        allocatedExpenses >= plan.recurringExpensesMonthly;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      children: [
        // 1. Compact hero directly on canvas
        Row(
          children: [
            Expanded(
              child: Text(
                primaryGoal != null
                    ? 'Коплю на: ${primaryGoal.title}'
                    : (controller.recurringExpenses.isNotEmpty
                        ? 'Траты на жизнь'
                        : 'Подушка безопасности'),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
            if (primaryGoal != null) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                decoration: BoxDecoration(
                  color: c.goldContainer,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  AppFormatters.daysRu(primaryGoal.daysLeft()),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: c.gold,
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 4),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            primaryGoal != null
                ? AppFormatters.money(saved, cur)
                : (controller.recurringExpenses.isNotEmpty
                    ? AppFormatters.money(plan.recurringExpensesMonthly, cur)
                    : AppFormatters.money(plan.emergencySaved, cur)),
            style: Theme.of(context).textTheme.displayMedium,
          ),
        ),
        const SizedBox(height: 3),
        if (primaryGoal != null) ...[
          Text(
            'из ${AppFormatters.money(target, cur)} · ${AppFormatters.percent(progress)} готово',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 10,
              backgroundColor: c.cardTint,
              color: c.primary,
            ),
          ),
        ] else
          Text(
            controller.recurringExpenses.isNotEmpty
                ? 'постоянные траты в месяц'
                : 'цель: ${AppFormatters.money(plan.emergencyRecommendedTotal, cur)}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        const SizedBox(height: 14),

        // 2. NEW: Compact daily goal check-in («План на сегодня»)
        if (primaryGoal != null && dailyGoalQuota > 0) ...[
          Material(
            color: c.goldContainer,
            borderRadius: BorderRadius.circular(18),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        todayRemaining <= 0
                            ? Icons.check_circle_rounded
                            : Icons.wb_sunny_rounded,
                        size: 17,
                        color: todayRemaining <= 0 ? c.primary : c.gold,
                      ),
                      const SizedBox(width: 7),
                      Expanded(
                        child: Text(
                          todayRemaining <= 0
                              ? 'Норма на сегодня выполнена!'
                              : 'Сегодня: ${AppFormatters.moneyCompact(savedToday, cur)} из ${AppFormatters.moneyCompact(dailyGoalQuota, cur)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: todayRemaining <= 0 ? c.primary : c.gold,
                          ),
                        ),
                      ),
                      if (todayRemaining > 0) ...[
                        const SizedBox(width: 6),
                        TextButton(
                          style: TextButton.styleFrom(
                            backgroundColor: c.goldBar,
                            foregroundColor: c.onGold,
                            visualDensity: VisualDensity.compact,
                            minimumSize: const Size(0, 30),
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            shape: const StadiumBorder(),
                          ),
                          onPressed: () => showDepositSheet(
                            context,
                            controller: controller,
                            goal: primaryGoal,
                            prefillAmount: todayRemaining,
                          ),
                          child: const Text(
                            '+ Норма',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 7),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(99),
                    child: LinearProgressIndicator(
                      value: todayProgress,
                      minHeight: 5,
                      backgroundColor: c.card.withValues(alpha: 0.45),
                      color: todayRemaining <= 0 ? c.primary : c.goldBar,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],

        // 3. Single bold daily answer block with «Что если?» shortcut
        Material(
          color: c.card,
          borderRadius: BorderRadius.circular(20),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => _showSimpleBreakdown(context),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Нужно зарабатывать в день',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ),
                      Icon(
                        Icons.help_outline_rounded,
                        size: 17,
                        color: c.teal,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      AppFormatters.money(plan.totalGrossNeededDaily, cur),
                      style: Theme.of(context).textTheme.displaySmall?.copyWith(
                            color: c.primary,
                          ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: _SubStat(
                          label: 'В неделю',
                          value: AppFormatters.money(
                            plan.totalGrossNeededWeekly,
                            cur,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _SubStat(
                          label: 'В месяц',
                          value: AppFormatters.money(
                            plan.totalGrossNeededMonthly,
                            cur,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          plan.taxRate > 0
                              ? 'С налогом ${(plan.taxRate * 100).round()}% · нажми для деталей'
                              : 'Без налога · нажми для деталей',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: c.textSecondary,
                          ),
                        ),
                      ),
                      if (primaryGoal != null) ...[
                        const SizedBox(width: 6),
                        ActionChip(
                          visualDensity: VisualDensity.compact,
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          backgroundColor: c.goldContainer,
                          avatar: Icon(
                            Icons.auto_awesome_rounded,
                            size: 15,
                            color: c.gold,
                          ),
                          label: Text(
                            'Что если?',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: c.gold,
                            ),
                          ),
                          onPressed: () => showWhatIfGoalSheet(
                            context,
                            controller: controller,
                            goal: primaryGoal,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),

        // 4. Compact Action Pills
        FilledButton.icon(
          style: FilledButton.styleFrom(
            minimumSize: const Size(double.infinity, 48),
          ),
          onPressed: () {
            if (primaryGoal != null) {
              showDepositSheet(
                context,
                controller: controller,
                goal: primaryGoal,
              );
            } else {
              showGoalEditorSheet(context, controller: controller);
            }
          },
          icon: const Icon(Icons.add_rounded, size: 20),
          label: Text(primaryGoal != null ? 'Отложить в цель' : 'Поставить цель'),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 44),
                ),
                onPressed: () =>
                    showIncomeSheet(context, controller: controller),
                icon: const Icon(Icons.south_west_rounded, size: 17),
                label: const Text('Доход'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 44),
                ),
                onPressed: () => showExpenseEditorSheet(
                  context,
                  controller: controller,
                  defaultRecurring: false,
                ),
                icon: const Icon(Icons.north_east_rounded, size: 17),
                label: const Text('Трата'),
              ),
            ),
          ],
        ),

        // 5. Live Monthly Expenses Pool Bar
        if (allocatedExpenses > 0 || plan.recurringExpensesMonthly > 0) ...[
          const SizedBox(height: 12),
          Material(
            color: c.card,
            borderRadius: BorderRadius.circular(18),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => onNavigateTab(2),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                child: Row(
                  children: [
                    Icon(
                      Icons.wallet_outlined,
                      color: poolCovered ? c.primary : c.teal,
                      size: 19,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        plan.recurringExpensesMonthly > 0
                            ? 'На траты: ${AppFormatters.moneyCompact(allocatedExpenses, cur)} из ${AppFormatters.moneyCompact(plan.recurringExpensesMonthly, cur)}'
                            : 'Отложено на траты: ${AppFormatters.moneyCompact(allocatedExpenses, cur)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    Icon(
                      Icons.chevron_right_rounded,
                      size: 19,
                      color: c.textSecondary,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],

        if (emergencyGoal != null && plan.emergencyRecommendedTotal > 0) ...[
          const SizedBox(height: 8),
          Material(
            color: c.card,
            borderRadius: BorderRadius.circular(18),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => onNavigateTab(1),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                child: Row(
                  children: [
                    Icon(Icons.shield_rounded, color: c.gold, size: 19),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Заначка: ${AppFormatters.moneyCompact(plan.emergencySaved, cur)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    Text(
                      AppFormatters.percent(plan.emergencyProgress),
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        color: c.gold,
                      ),
                    ),
                    Icon(
                      Icons.chevron_right_rounded,
                      size: 19,
                      color: c.textSecondary,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],

        if (controller.transactions.isNotEmpty) ...[
          const SizedBox(height: 18),
          Padding(
            padding: const EdgeInsets.only(left: 2, bottom: 6),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'ПОСЛЕДНИЕ ЗАПИСИ',
                    style: Theme.of(context).textTheme.labelMedium,
                  ),
                ),
                if (settings.streakCount > 0)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: c.goldContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'Серия: ${AppFormatters.daysRu(settings.streakCount)}',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: c.gold,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          for (final tx in controller.transactions.take(4))
            _CanvasTxRow(tx: tx, controller: controller),
        ],
      ],
    );
  }
}

class _SubStat extends StatelessWidget {
  const _SubStat({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 1),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 15.5,
              fontWeight: FontWeight.w700,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ],
    );
  }
}

class _BreakdownItem extends StatelessWidget {
  const _BreakdownItem({
    required this.label,
    required this.value,
    this.bold = false,
    this.highlight,
    this.dotColor,
  });

  final String label;
  final String value;
  final bool bold;
  final Color? highlight;
  final Color? dotColor;

  @override
  Widget build(BuildContext context) {
    final c = context.pocket;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          if (dotColor != null) ...[
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: dotColor,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 8),
          ],
          Expanded(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 14,
                fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
                color: bold ? c.textPrimary : c.textSecondary,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: highlight ?? c.textPrimary,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

class _CanvasTxRow extends StatelessWidget {
  const _CanvasTxRow({required this.tx, required this.controller});
  final FinanceTransaction tx;
  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final c = context.pocket;
    final cur = controller.activeCurrency;
    final amount = controller.convertToActive(tx.amount, tx.currency);
    final sign = tx.isPositive ? '+' : '−';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 8),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: tx.isPositive ? c.primaryContainer : c.cardTint,
              shape: BoxShape.circle,
            ),
            child: Icon(
              tx.isPositive
                  ? Icons.arrow_downward_rounded
                  : Icons.arrow_upward_rounded,
              size: 16,
              color: tx.isPositive ? c.primary : c.textSecondary,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tx.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  tx.splitSummary.isNotEmpty
                      ? tx.splitSummary
                      : AppFormatters.dayMonth(tx.date),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '$sign${AppFormatters.money(amount, cur)}',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: tx.isPositive ? c.primary : c.textPrimary,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
