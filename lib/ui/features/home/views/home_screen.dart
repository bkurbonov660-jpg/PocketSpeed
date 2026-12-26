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

/// Classic, calm Home screen inspired by Apple Wallet, Wise & Mercury.
/// One clear focus number, restrained slate palette, progressive disclosure,
/// and contextual `?` help tooltips.
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.controller,
    required this.onNavigateTab,
  });

  final AppController controller;
  final ValueChanged<int> onNavigateTab;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _showBreakdown = false;

  void _openGuide() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const GuideScreen()),
    );
  }

  void _openFaq() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const FaqScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.pocket;
    final controller = widget.controller;
    final plan = controller.plan;
    final cur = controller.activeCurrency;
    final primaryGoal = controller.primaryGoal;
    final emergencyGoal = controller.emergencyGoal;
    final settings = controller.settings;

    final primarySaved = primaryGoal == null
        ? 0.0
        : controller.convertToActive(
            primaryGoal.savedAmount,
            primaryGoal.currency,
          );
    final primaryTarget = primaryGoal == null
        ? 0.0
        : controller.convertToActive(
            primaryGoal.targetAmount,
            primaryGoal.currency,
          );
    final primaryRemaining =
        (primaryTarget - primarySaved).clamp(0.0, double.infinity);
    final primaryProgress = primaryGoal?.progress ?? 0.0;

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
                width: 28,
                height: 28,
                fit: BoxFit.cover,
                semanticLabel: 'Логотип Finora',
              ),
            ),
            const SizedBox(width: 9),
            const Text('Finora'),
          ],
        ),
        actions: [
          CurrencyPickerButton(controller: controller),
          IconButton(
            tooltip: 'Подсказки и обучение',
            icon: Icon(Icons.help_outline_rounded, color: c.textSecondary),
            onPressed: () => showQuickOverviewSheet(
              context,
              onOpenGuide: _openGuide,
              onOpenFaq: _openFaq,
            ),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: RefreshIndicator(
        color: c.primary,
        onRefresh: () => controller.refreshRates(userInitiated: true),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
          children: [
            // 1. Classic Primary Goal Card (flat white, hairline border, quiet hierarchy)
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
                            primaryGoal?.title ?? 'Основная цель',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ),
                        if (primaryGoal != null)
                          Text(
                            '${AppFormatters.daysRu(primaryGoal.daysLeft())} · ${AppFormatters.percent(primaryProgress)}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        AppFormatters.money(primarySaved, cur),
                        style: Theme.of(context).textTheme.displaySmall,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      primaryGoal != null
                          ? 'из ${AppFormatters.money(primaryTarget, cur)}  ·  осталось ${AppFormatters.moneyCompact(primaryRemaining, cur)}'
                          : 'Нажмите «Создать цель», чтобы начать расчёт',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 14),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: primaryProgress,
                        minHeight: 6,
                        backgroundColor: c.cardTint,
                        color: c.primary,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton(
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
                            child: Text(
                              primaryGoal != null ? 'Пополнить' : 'Создать цель',
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => showIncomeSheet(
                              context,
                              controller: controller,
                            ),
                            child: const Text('Доход'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                          ),
                          onPressed: () => showExpenseEditorSheet(
                            context,
                            controller: controller,
                            defaultRecurring: false,
                          ),
                          child: const Text('Расход'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            // 2. Clean Required Income Plan Card (progressive disclosure for breakdown)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            'Нужно зарабатывать',
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                        const InfoHelpButton(topic: HelpTopic.requiredIncome),
                        const SizedBox(width: 4),
                        Flexible(
                          fit: FlexFit.loose,
                          child: Align(
                            alignment: Alignment.centerRight,
                            child: Text(
                              settings.taxRegime.shortLabel,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        '${AppFormatters.money(plan.totalGrossNeededMonthly, cur)} / мес.',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'до налога · чистыми ${AppFormatters.money(plan.totalNetNeededMonthly, cur)}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 14),
                    Divider(height: 1, color: c.border),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _QuietStatColumn(
                            label: 'В неделю',
                            value: AppFormatters.money(
                              plan.totalGrossNeededWeekly,
                              cur,
                            ),
                          ),
                        ),
                        Container(width: 1, height: 34, color: c.border),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(left: 16),
                            child: _QuietStatColumn(
                              label: 'В день',
                              value: AppFormatters.money(
                                plan.totalGrossNeededDaily,
                                cur,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: () =>
                          setState(() => _showBreakdown = !_showBreakdown),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          children: [
                            Text(
                              _showBreakdown
                                  ? 'Скрыть детали расчёта'
                                  : 'Подробнее о расчёте',
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                                color: c.primary,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Icon(
                              _showBreakdown
                                  ? Icons.keyboard_arrow_up_rounded
                                  : Icons.keyboard_arrow_down_rounded,
                              size: 18,
                              color: c.primary,
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (_showBreakdown) ...[
                      const SizedBox(height: 6),
                      _SimpleRow(
                        label: 'На цели (чистыми)',
                        value: AppFormatters.money(plan.goalsMonthlyTotal, cur),
                      ),
                      _SimpleRow(
                        label: settings.includeEmergencyInPlan
                            ? 'Резервный фонд'
                            : 'Резервный фонд (выключен)',
                        value: AppFormatters.money(
                          plan.emergencyIncludedMonthly,
                          cur,
                        ),
                      ),
                      _SimpleRow(
                        label: 'Регулярные расходы',
                        value: AppFormatters.money(
                          plan.recurringExpensesMonthly,
                          cur,
                        ),
                      ),
                      _SimpleRow(
                        label: 'Налог (${(plan.taxRate * 100).round()}%)',
                        value: AppFormatters.money(plan.taxAmountMonthly, cur),
                        bold: true,
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            // 3. Quiet Emergency Fund Row + Streak Snapshot
            Card(
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  if (emergencyGoal != null)
                    InkWell(
                      onTap: () => widget.onNavigateTab(1),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.shield_outlined,
                                  size: 20,
                                  color: c.teal,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    'Резервный фонд',
                                    style:
                                        Theme.of(context).textTheme.titleMedium,
                                  ),
                                ),
                                Text(
                                  AppFormatters.percent(plan.emergencyProgress),
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: c.teal,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Icon(
                                  Icons.chevron_right_rounded,
                                  size: 20,
                                  color: c.textSecondary,
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: plan.emergencyProgress,
                                minHeight: 5,
                                backgroundColor: c.cardTint,
                                color: c.teal,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Flexible(
                                  child: Text(
                                    '${AppFormatters.moneyCompact(plan.emergencySaved, cur)} из ${AppFormatters.moneyCompact(plan.emergencyRecommendedTotal, cur)}',
                                    overflow: TextOverflow.ellipsis,
                                    style:
                                        Theme.of(context).textTheme.bodySmall,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: Text(
                                    '${settings.emergencyMonthsTarget} мес. расходов',
                                    overflow: TextOverflow.ellipsis,
                                    textAlign: TextAlign.end,
                                    style:
                                        Theme.of(context).textTheme.bodySmall,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  if (emergencyGoal != null)
                    Divider(height: 1, color: c.border),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.check_circle_outline_rounded,
                          size: 19,
                          color: c.success,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            settings.streakCount > 0
                                ? 'Серия накоплений: ${AppFormatters.daysRu(settings.streakCount)}'
                                : 'Сделайте первый шаг сегодня',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ),
                        const InfoHelpButton(
                          topic: HelpTopic.streakAndMilestones,
                          size: 18,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // 4. Clean Classic Transactions Header & List
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'ПОСЛЕДНИЕ ОПЕРАЦИИ',
                      style: Theme.of(context).textTheme.labelMedium,
                    ),
                  ),
                  InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: () => widget.onNavigateTab(2),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 2,
                      ),
                      child: Text(
                        'Все расходы',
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
            const SizedBox(height: 6),
            Card(
              child: controller.transactions.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.all(20),
                      child: Text(
                        'Здесь появятся ваши пополнения, доходы и расходы.',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    )
                  : Column(
                      children: [
                        for (int i = 0;
                            i < controller.transactions.take(5).length;
                            i++) ...[
                          _ClassicTxRow(
                            tx: controller.transactions[i],
                            controller: controller,
                          ),
                          if (i < controller.transactions.take(5).length - 1)
                            Divider(height: 1, indent: 60, color: c.border),
                        ],
                      ],
                    ),
            ),
            const SizedBox(height: 16),
            Center(
              child: Text(
                controller.rates.isFallback
                    ? 'Базовый курс ЦБ РФ · потяните вниз, чтобы обновить'
                    : 'Курс: ${controller.rates.source} · ${AppFormatters.dateTime(controller.rates.updatedAt)}',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuietStatColumn extends StatelessWidget {
  const _QuietStatColumn({required this.label, required this.value});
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
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: context.pocket.textPrimary,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ],
    );
  }
}

class _SimpleRow extends StatelessWidget {
  const _SimpleRow({
    required this.label,
    required this.value,
    this.bold = false,
  });

  final String label;
  final String value;
  final bool bold;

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
                fontSize: 14,
                fontWeight: bold ? FontWeight.w600 : FontWeight.w400,
                color: bold ? c.textPrimary : c.textSecondary,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: bold ? FontWeight.w700 : FontWeight.w600,
              color: c.textPrimary,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

class _ClassicTxRow extends StatelessWidget {
  const _ClassicTxRow({required this.tx, required this.controller});
  final FinanceTransaction tx;
  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final c = context.pocket;
    final cur = controller.activeCurrency;
    final amount = controller.convertToActive(tx.amount, tx.currency);

    final (IconData icon, String sign, Color amtColor) = switch (tx.type) {
      TransactionType.income => (
          Icons.south_west_rounded,
          '+',
          c.success,
        ),
      TransactionType.goalDeposit => (
          Icons.savings_outlined,
          '+',
          c.success,
        ),
      TransactionType.emergencyDeposit => (
          Icons.shield_outlined,
          '+',
          c.teal,
        ),
      TransactionType.expense => (
          Icons.north_east_rounded,
          '−',
          c.textPrimary,
        ),
      TransactionType.goalWithdrawal => (
          Icons.swap_horiz_rounded,
          '−',
          c.textPrimary,
        ),
    };

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: c.cardTint,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: c.textSecondary),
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
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  tx.splitSummary.isNotEmpty
                      ? tx.splitSummary
                      : '${tx.type.label} · ${AppFormatters.dayMonth(tx.date)}',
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
              fontSize: 14.5,
              fontWeight: FontWeight.w600,
              color: amtColor,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
