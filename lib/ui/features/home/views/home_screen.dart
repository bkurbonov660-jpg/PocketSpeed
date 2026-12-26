import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/finance_transaction.dart';
import '../../../core/app_controller.dart';
import '../../../core/app_theme.dart';
import '../../../core/formatters.dart';
import '../../../core/widgets/currency_picker_button.dart';
import '../../../core/widgets/help_sheet.dart';
import '../../expenses/views/transaction_sheets.dart';
import '../../goals/views/goal_editor_sheet.dart';
import '../../help/views/faq_screen.dart';
import '../../help/views/guide_screen.dart';

/// Radically simplified, unmistakable Finora v3.0 Home screen («План»).
/// Zero AI-slop box-soup, crystal-clear empty state, and one bold daily answer.
class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.controller,
    required this.onNavigateTab,
  });

  final AppController controller;
  final ValueChanged<int> onNavigateTab;

  void _openGuide(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const GuideScreen()),
    );
  }

  void _openFaq(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const FaqScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.pocket;
    final primaryGoal = controller.primaryGoal;
    final hasAnyData =
        primaryGoal != null || controller.recurringExpenses.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 20,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(9),
              child: Image.asset(
                'assets/images/finora_icon.png',
                width: 28,
                height: 28,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 9),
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
              onOpenGuide: () => _openGuide(context),
              onOpenFaq: () => _openFaq(context),
            ),
          ),
          const SizedBox(width: 8),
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

/// Crystal-clear 3-step welcome when the user has no goals or expenses yet.
/// Never shows confusing phantom numbers like "12 500 ₽/мес."!
class _CleanWelcomeBody extends StatelessWidget {
  const _CleanWelcomeBody({required this.controller});
  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final c = context.pocket;
    return ListView(
      padding: const EdgeInsets.fromLTRB(22, 24, 22, 110),
      children: [
        Text(
          'Посчитаем,\nсколько копить',
          style: TextStyle(
            fontSize: 34,
            fontWeight: FontWeight.w800,
            letterSpacing: -1.1,
            height: 1.08,
            color: c.textPrimary,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Без таблиц и сложных терминов. Просто одна понятная цифра в день.',
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: c.textSecondary,
                fontWeight: FontWeight.w400,
              ),
        ),
        const SizedBox(height: 28),
        _WelcomeStep(
          num: '1',
          title: 'Назови мечту',
          subtitle: 'Например: телефон, машина или квартира',
        ),
        const SizedBox(height: 18),
        _WelcomeStep(
          num: '2',
          title: 'Укажи траты на жизнь',
          subtitle: 'Примерно — еда, жильё, проезд',
        ),
        const SizedBox(height: 18),
        _WelcomeStep(
          num: '3',
          title: 'Увидь цифру в день',
          subtitle: 'Сколько откладывать и сколько зарабатывать',
        ),
        const SizedBox(height: 36),
        FilledButton.icon(
          style: FilledButton.styleFrom(
            minimumSize: const Size(double.infinity, 56),
          ),
          onPressed: () =>
              showGoalEditorSheet(context, controller: controller),
          icon: const Icon(Icons.add_rounded, size: 22),
          label: const Text('Поставить первую цель'),
        ),
        const SizedBox(height: 12),
        Center(
          child: TextButton(
            onPressed: () => controller.restoreDemoData(),
            child: Text(
              'Посмотреть на примере («На квартиру»)',
              style: TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w600,
                color: c.textSecondary,
              ),
            ),
          ),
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
          width: 36,
          height: 36,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: c.cardTint,
            shape: BoxShape.circle,
          ),
          child: Text(
            num,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: c.primary,
            ),
          ),
        ),
        const SizedBox(width: 14),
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
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: c.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(22, 4, 22, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Из чего сложилась цифра',
                style: Theme.of(ctx).textTheme.titleLarge,
              ),
              const SizedBox(height: 6),
              Text(
                'Сложили мечту, траты на жизнь и налог (если выбран).',
                style: Theme.of(ctx).textTheme.bodyMedium,
              ),
              const SizedBox(height: 16),
              _BreakdownItem(
                label: 'На мечту',
                value: '${AppFormatters.money(plan.goalsMonthlyTotal, cur)}/мес',
              ),
              _BreakdownItem(
                label: 'На жизнь (еда, жильё, счета)',
                value:
                    '${AppFormatters.money(plan.recurringExpensesMonthly, cur)}/мес',
              ),
              if (plan.emergencyIncludedMonthly > 0)
                _BreakdownItem(
                  label: 'В заначку',
                  value:
                      '${AppFormatters.money(plan.emergencyIncludedMonthly, cur)}/мес',
                ),
              if (plan.taxRate > 0)
                _BreakdownItem(
                  label: 'Налог (${(plan.taxRate * 100).round()}%)',
                  value:
                      '${AppFormatters.money(plan.taxAmountMonthly, cur)}/мес',
                ),
              const SizedBox(height: 10),
              Divider(color: c.border),
              const SizedBox(height: 10),
              _BreakdownItem(
                label: 'Итого нужно зарабатывать',
                value:
                    '${AppFormatters.money(plan.totalGrossNeededMonthly, cur)}/мес',
                bold: true,
                highlight: c.primary,
              ),
              const SizedBox(height: 18),
              FilledButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('Всё понятно'),
              ),
            ],
          ),
        );
      },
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

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 112),
      children: [
        // 1. PURE CANVAS HERO (no ugly bordered box!)
        Row(
          children: [
            Expanded(
              child: Text(
                primaryGoal != null
                    ? 'Коплю на: ${primaryGoal.title}'
                    : 'Траты на жизнь',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
            if (primaryGoal != null)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: c.cardTint,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  AppFormatters.daysRu(primaryGoal.daysLeft()),
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: c.textPrimary,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            primaryGoal != null
                ? AppFormatters.money(saved, cur)
                : AppFormatters.money(plan.recurringExpensesMonthly, cur),
            style: Theme.of(context).textTheme.displayMedium,
          ),
        ),
        const SizedBox(height: 4),
        if (primaryGoal != null) ...[
          Text(
            'из ${AppFormatters.money(target, cur)}  ·  ${AppFormatters.percent(progress)} готово',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 14),
          // Bold tactile capsule progress track
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 12,
              backgroundColor: c.cardTint,
              color: c.primary,
            ),
          ),
        ] else
          Text(
            'постоянные расходы в месяц',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        const SizedBox(height: 24),

        // 2. ONE BOLD ANSWER BLOCK (borderless tonal surface — zero truncation!)
        Material(
          color: c.card,
          borderRadius: BorderRadius.circular(26),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => _showSimpleBreakdown(context),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Нужно зарабатывать в день',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ),
                      const Icon(
                        Icons.help_outline_rounded,
                        size: 18,
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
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
                  const SizedBox(height: 14),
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
                  const SizedBox(height: 12),
                  Text(
                    plan.taxRate > 0
                        ? 'С налогом ${(plan.taxRate * 100).round()}% · Нажмите, чтобы узнать как посчитали'
                        : 'Без налога · Нажмите, чтобы узнать как посчитали',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: c.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),

        // 3. UNMISTAKABLE ACTIONS (never wrap to 2 ugly lines!)
        FilledButton.icon(
          style: FilledButton.styleFrom(
            minimumSize: const Size(double.infinity, 54),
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
          icon: const Icon(Icons.add_rounded, size: 22),
          label: Text(
            primaryGoal != null ? 'Отложить в цель' : 'Поставить цель',
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => showIncomeSheet(
                  context,
                  controller: controller,
                ),
                icon: const Icon(Icons.south_west_rounded, size: 18),
                label: const Text('Доход'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => showExpenseEditorSheet(
                  context,
                  controller: controller,
                  defaultRecurring: false,
                ),
                icon: const Icon(Icons.north_east_rounded, size: 18),
                label: const Text('Трата'),
              ),
            ),
          ],
        ),

        // 4. Compact 1-line Заначка pill (only if active)
        if (emergencyGoal != null && plan.emergencyRecommendedTotal > 0) ...[
          const SizedBox(height: 16),
          Material(
            color: c.card,
            borderRadius: BorderRadius.circular(20),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => onNavigateTab(1),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                child: Row(
                  children: [
                    Icon(Icons.shield_outlined, color: c.teal, size: 20),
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
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: c.teal,
                      ),
                    ),
                    const SizedBox(width: 2),
                    Icon(
                      Icons.chevron_right_rounded,
                      size: 20,
                      color: c.textSecondary,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],

        // 5. Minimal Recent History right on canvas
        if (controller.transactions.isNotEmpty) ...[
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'ПОСЛЕДНИЕ ЗАПИСИ',
                    style: Theme.of(context).textTheme.labelMedium,
                  ),
                ),
                if (settings.streakCount > 0)
                  Text(
                    'Серия: ${AppFormatters.daysRu(settings.streakCount)}',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: c.primary,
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
        const SizedBox(height: 2),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 17,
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
  });

  final String label;
  final String value;
  final bool bold;
  final Color? highlight;

  @override
  Widget build(BuildContext context) {
    final c = context.pocket;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 15,
                fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
                color: bold ? c.textPrimary : c.textSecondary,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 15,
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
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: tx.isPositive ? c.primaryContainer : c.cardTint,
              shape: BoxShape.circle,
            ),
            child: Icon(
              tx.isPositive
                  ? Icons.arrow_downward_rounded
                  : Icons.arrow_upward_rounded,
              size: 18,
              color: tx.isPositive ? c.primary : c.textSecondary,
            ),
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
                    fontSize: 15.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  AppFormatters.dayMonth(tx.date),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          Text(
            '$sign${AppFormatters.money(amount, cur)}',
            style: TextStyle(
              fontSize: 15,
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
