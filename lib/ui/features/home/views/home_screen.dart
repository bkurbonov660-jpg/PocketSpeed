import 'package:material_ui/material_ui.dart';

import '../../../../domain/calculators/finance_calculator.dart';
import '../../../../domain/models/finance_transaction.dart';
import '../../../core/app_controller.dart';
import '../../../core/app_theme.dart';
import '../../../core/formatters.dart';
import '../../../core/widgets/currency_chip_bar.dart';
import '../../../core/widgets/milestone_badge.dart';
import '../../../core/widgets/progress_ring.dart';
import '../../expenses/views/transaction_sheets.dart';
import '../../goals/views/goal_editor_sheet.dart';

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
    final plan = controller.plan;
    final cur = controller.activeCurrency;
    final primaryGoal = controller.primaryGoal;
    final emergencyGoal = controller.emergencyGoal;
    final settings = controller.settings;

    final primarySaved = primaryGoal == null
        ? 0.0
        : controller.convertToActive(primaryGoal.savedAmount, primaryGoal.currency);
    final primaryTarget = primaryGoal == null
        ? 0.0
        : controller.convertToActive(primaryGoal.targetAmount, primaryGoal.currency);
    final primaryRemaining = (primaryTarget - primarySaved).clamp(0.0, double.infinity);
    final primaryProgress = primaryGoal?.progress ?? 0.0;

    final nudge = FinanceCalculator.supportiveMessage(
      progress: primaryProgress,
      streakCount: settings.streakCount,
      emergencyFunded: plan.emergencyProgress >= 1.0,
    );

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          color: c.primary,
          onRefresh: () => controller.refreshRates(userInitiated: true),
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                  child: Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [c.heroGradientStart, c.heroGradientEnd],
                          ),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.trending_up_rounded,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'PocketSpeed',
                              style: Theme.of(context).textTheme.headlineSmall,
                            ),
                            Text(
                              'Спокойный план к целям',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      _StreakPill(streakCount: settings.streakCount),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: CurrencyChipBar(
                  selected: cur,
                  onSelected: controller.setActiveDisplayCurrency,
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
                sliver: SliverList.list(
                  children: [
                    // 1. Hero Goal Card (calm cool gradient + luminous ring + warm CTA)
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            c.heroGradientStart,
                            c.heroGradientMid,
                            c.heroGradientEnd,
                          ],
                        ),
                        borderRadius: BorderRadius.circular(28),
                        boxShadow: [
                          BoxShadow(
                            color: c.heroGradientStart.withValues(alpha: 0.24),
                            blurRadius: 20,
                            offset: const Offset(0, 10),
                          ),
                        ],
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
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.white.withValues(alpha: 0.16),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Text(
                                        primaryGoal != null
                                            ? 'Основная цель • ${AppFormatters.daysRu(primaryGoal.daysLeft())}'
                                            : 'Добавьте первую цель',
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                          color: c.onHeroMuted,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    Text(
                                      primaryGoal?.title ?? 'Ваша мечта ждёт старта',
                                      style: TextStyle(
                                        fontSize: 22,
                                        fontWeight: FontWeight.w800,
                                        color: c.onHero,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    FittedBox(
                                      fit: BoxFit.scaleDown,
                                      alignment: Alignment.centerLeft,
                                      child: Text(
                                        AppFormatters.money(primarySaved, cur),
                                        style: TextStyle(
                                          fontSize: 34,
                                          fontWeight: FontWeight.w900,
                                          letterSpacing: -0.9,
                                          color: c.onHero,
                                          fontFeatures: const [
                                            FontFeature.tabularFigures(),
                                          ],
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      primaryGoal != null
                                          ? 'из ${AppFormatters.money(primaryTarget, cur)} • осталось ${AppFormatters.moneyCompact(primaryRemaining, cur)}'
                                          : 'Создайте цель с суммой и сроком',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: c.onHeroMuted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              ProgressRing(
                                progress: primaryProgress,
                                size: 96,
                                strokeWidth: 10,
                                trackColor: Colors.white.withValues(alpha: 0.2),
                                startColor: const Color(0xFF7BE8DF),
                                endColor: const Color(0xFF9DF7C3),
                                child: Text(
                                  AppFormatters.percent(primaryProgress),
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w900,
                                    color: c.onHero,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.spa_rounded,
                                  size: 18,
                                  color: c.onHeroMuted,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    nudge,
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: c.onHero,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                flex: 5,
                                child: FilledButton.icon(
                                  style: FilledButton.styleFrom(
                                    backgroundColor: c.warmAccent,
                                    foregroundColor: c.onWarmAccent,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 12,
                                    ),
                                  ),
                                  onPressed: () {
                                    if (primaryGoal != null) {
                                      showDepositSheet(
                                        context,
                                        controller: controller,
                                        goal: primaryGoal,
                                      );
                                    } else {
                                      showGoalEditorSheet(
                                        context,
                                        controller: controller,
                                      );
                                    }
                                  },
                                  icon: const Icon(Icons.add_rounded, size: 22),
                                  label: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      primaryGoal != null
                                          ? 'Пополнить'
                                          : 'Создать цель',
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                flex: 4,
                                child: FilledButton.tonalIcon(
                                  style: FilledButton.styleFrom(
                                    backgroundColor:
                                        Colors.white.withValues(alpha: 0.18),
                                    foregroundColor: c.onHero,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 12,
                                    ),
                                  ),
                                  onPressed: () => showIncomeSheet(
                                    context,
                                    controller: controller,
                                  ),
                                  icon: const Icon(
                                    Icons.south_west_rounded,
                                    size: 18,
                                  ),
                                  label: const FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text('Доход'),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              IconButton.filledTonal(
                                tooltip: 'Добавить расход',
                                style: IconButton.styleFrom(
                                  backgroundColor:
                                      Colors.white.withValues(alpha: 0.18),
                                  foregroundColor: c.onHero,
                                  minimumSize: const Size(52, 52),
                                ),
                                onPressed: () => showExpenseEditorSheet(
                                  context,
                                  controller: controller,
                                  defaultRecurring: false,
                                ),
                                icon: const Icon(Icons.north_east_rounded),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // 2. Required Income Calculator Card (Gross & Net)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    'Сколько нужно зарабатывать',
                                    style:
                                        Theme.of(context).textTheme.titleMedium,
                                  ),
                                ),
                                InkWell(
                                  borderRadius: BorderRadius.circular(16),
                                  onTap: () => onNavigateTab(2),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: c.primaryContainer,
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    child: Text(
                                      '${settings.taxRegime.shortLabel} (${(plan.taxRate * 100).round()}%)',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w800,
                                        color: c.primary,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Text(
                                '${AppFormatters.money(plan.totalGrossNeededMonthly, cur)} / мес.',
                                style: Theme.of(context).textTheme.headlineMedium,
                              ),
                            ),
                            Text(
                              'до вычета налога (чистыми: ${AppFormatters.money(plan.totalNetNeededMonthly, cur)})',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            const SizedBox(height: 14),
                            Row(
                              children: [
                                Expanded(
                                  child: _MiniMetricTile(
                                    label: 'В неделю (до налога)',
                                    value: AppFormatters.money(
                                      plan.totalGrossNeededWeekly,
                                      cur,
                                    ),
                                    icon: Icons.date_range_rounded,
                                    color: c.primary,
                                    bg: c.cardTint,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: _MiniMetricTile(
                                    label: 'В день (до налога)',
                                    value: AppFormatters.money(
                                      plan.totalGrossNeededDaily,
                                      cur,
                                    ),
                                    icon: Icons.today_rounded,
                                    color: c.teal,
                                    bg: c.cardTint,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            _BreakdownLine(
                              label: 'Цели (в месяц чистыми)',
                              value: AppFormatters.money(
                                plan.goalsMonthlyTotal,
                                cur,
                              ),
                            ),
                            _BreakdownLine(
                              label: settings.includeEmergencyInPlan
                                  ? 'Резервный фонд (в плане)'
                                  : 'Резервный фонд (не включён)',
                              value: AppFormatters.money(
                                plan.emergencyIncludedMonthly,
                                cur,
                              ),
                            ),
                            _BreakdownLine(
                              label: 'Регулярные расходы',
                              value: AppFormatters.money(
                                plan.recurringExpensesMonthly,
                                cur,
                              ),
                            ),
                            _BreakdownLine(
                              label:
                                  'Налог (${(plan.taxRate * 100).round()}%)',
                              value: AppFormatters.money(
                                plan.taxAmountMonthly,
                                cur,
                              ),
                              isEmphasized: true,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // 3. Milestones card (behavioral nudges)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.emoji_events_rounded,
                                    color: c.success, size: 22),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'Маленькие победы',
                                    style:
                                        Theme.of(context).textTheme.titleMedium,
                                  ),
                                ),
                                Text(
                                  AppFormatters.percent(primaryProgress),
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                    color: c.success,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            MilestoneStrip(progress: primaryProgress),
                            const SizedBox(height: 10),
                            Text(
                              'Регулярные небольшие пополнения поддерживают ритм и снижают стресс на длинной дистанции.',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // 4. Emergency fund quick snapshot card
                    if (emergencyGoal != null) ...[
                      Card(
                        child: InkWell(
                          borderRadius: BorderRadius.circular(22),
                          onTap: () => onNavigateTab(1),
                          child: Padding(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(10),
                                      decoration: BoxDecoration(
                                        color: c.tealContainer,
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                      child: Icon(
                                        Icons.shield_rounded,
                                        color: c.teal,
                                        size: 24,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Резерв «На чёрный день»',
                                            style: Theme.of(context)
                                                .textTheme
                                                .titleMedium,
                                          ),
                                          Text(
                                            'Цель: ${settings.emergencyMonthsTarget} мес. расходов',
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodySmall,
                                          ),
                                        ],
                                      ),
                                    ),
                                    Text(
                                      AppFormatters.percent(
                                          plan.emergencyProgress),
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w800,
                                        color: c.teal,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 14),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: LinearProgressIndicator(
                                    value: plan.emergencyProgress,
                                    minHeight: 10,
                                    backgroundColor: c.cardTint,
                                    color: c.teal,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Flexible(
                                      child: Text(
                                        '${AppFormatters.moneyCompact(plan.emergencySaved, cur)} из ${AppFormatters.moneyCompact(plan.emergencyRecommendedTotal, cur)}',
                                        overflow: TextOverflow.ellipsis,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Flexible(
                                      child: Text(
                                        'Совет: +${AppFormatters.moneyCompact(plan.emergencyMonthlySuggested, cur)}/мес',
                                        overflow: TextOverflow.ellipsis,
                                        textAlign: TextAlign.end,
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                          color: c.teal,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],

                    // 5. Recent transactions card
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    'Последние движения',
                                    style:
                                        Theme.of(context).textTheme.titleMedium,
                                  ),
                                ),
                                TextButton(
                                  onPressed: () => onNavigateTab(2),
                                  child: const Text('Расходы'),
                                ),
                              ],
                            ),
                            if (controller.transactions.isEmpty)
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 12),
                                child: Text(
                                  'Здесь появятся ваши пополнения, доходы и автораспределения.',
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                              )
                            else
                              for (final tx
                                  in controller.transactions.take(5)) ...[
                                _TransactionTile(
                                  tx: tx,
                                  controller: controller,
                                ),
                                if (tx != controller.transactions.take(5).last)
                                  Divider(height: 16, color: c.border),
                              ],
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Center(
                      child: Text(
                        controller.rates.isFallback
                            ? 'Базовый курс ЦБ РФ • потяните вниз для обновления'
                            : 'Курс обновлён ${AppFormatters.dateTime(controller.rates.updatedAt)} (${controller.rates.source})',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StreakPill extends StatelessWidget {
  const _StreakPill({required this.streakCount});
  final int streakCount;

  @override
  Widget build(BuildContext context) {
    final c = context.pocket;
    return Semantics(
      label: 'Серия накоплений: $streakCount дней',
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: c.warmContainer,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: c.warmAccent.withValues(alpha: 0.35)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.local_fire_department_rounded,
              size: 18,
              color: c.warmAccent,
            ),
            const SizedBox(width: 4),
            Text(
              '$streakCount дн.',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: c.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniMetricTile extends StatelessWidget {
  const _MiniMetricTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    required this.bg,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final Color bg;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: color,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BreakdownLine extends StatelessWidget {
  const _BreakdownLine({
    required this.label,
    required this.value,
    this.isEmphasized = false,
  });

  final String label;
  final String value;
  final bool isEmphasized;

  @override
  Widget build(BuildContext context) {
    final c = context.pocket;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 15,
                fontWeight: isEmphasized ? FontWeight.w700 : FontWeight.w500,
                color: isEmphasized ? c.textPrimary : c.textSecondary,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: isEmphasized ? c.primary : c.textPrimary,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

class _TransactionTile extends StatelessWidget {
  const _TransactionTile({
    required this.tx,
    required this.controller,
  });

  final FinanceTransaction tx;
  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final c = context.pocket;
    final cur = controller.activeCurrency;
    final converted = controller.convertToActive(tx.amount, tx.currency);

    final (IconData icon, Color fg, Color bg, String sign) = switch (tx.type) {
      TransactionType.income => (
          Icons.south_west_rounded,
          c.primary,
          c.primaryContainer,
          '+',
        ),
      TransactionType.goalDeposit => (
          Icons.savings_rounded,
          c.success,
          c.successContainer,
          '+',
        ),
      TransactionType.emergencyDeposit => (
          Icons.shield_rounded,
          c.teal,
          c.tealContainer,
          '+',
        ),
      TransactionType.expense => (
          Icons.receipt_long_rounded,
          c.textSecondary,
          c.cardTint,
          '−',
        ),
      TransactionType.goalWithdrawal => (
          Icons.swap_horiz_rounded,
          c.textSecondary,
          c.cardTint,
          '−',
        ),
    };

    return Row(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(13),
          ),
          child: Icon(icon, color: fg, size: 22),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                tx.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                tx.splitSummary.isNotEmpty
                    ? tx.splitSummary
                    : '${tx.type.label} • ${AppFormatters.dayMonth(tx.date)}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Text(
          '$sign${AppFormatters.money(converted, cur)}',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: tx.isPositive ? fg : c.textPrimary,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}
