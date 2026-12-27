import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/expense_item.dart';
import '../../../../domain/models/tax_regime.dart';
import '../../../core/app_controller.dart';
import '../../../core/app_theme.dart';
import '../../../core/formatters.dart';
import '../../../core/widgets/currency_picker_button.dart';
import '../../../core/widgets/help_sheet.dart';
import 'transaction_sheets.dart';

enum _SpendFilter { all, monthly, once }

/// Ultra-simple Expenses & Monthly Budget Pool screen («Траты»).
/// Clearly shows how much money from income auto-distribution went into expenses this month
/// and lets users close/reopen one-time expenses in one tap.
class ExpensesScreen extends StatefulWidget {
  const ExpensesScreen({super.key, required this.controller});

  final AppController controller;

  @override
  State<ExpensesScreen> createState() => _ExpensesScreenState();
}

class _ExpensesScreenState extends State<ExpensesScreen> {
  _SpendFilter _filter = _SpendFilter.all;

  @override
  Widget build(BuildContext context) {
    final c = context.pocket;
    final controller = widget.controller;
    final cur = controller.activeCurrency;
    final plan = controller.plan;
    final settings = controller.settings;
    final allocated = controller.expensesAllocatedThisMonth;
    final closedOnce = controller.closedOneTimeThisMonth;
    final unpaidCount = controller.unpaidOneTimeExpenses.length;

    final filtered = switch (_filter) {
      _SpendFilter.all => controller.expenses,
      _SpendFilter.monthly => controller.recurringExpenses,
      _SpendFilter.once => controller.oneTimeExpenses,
    };

    final monthlyNeed = plan.recurringExpensesMonthly;
    final poolProgress = monthlyNeed > 0
        ? (allocated / monthlyNeed).clamp(0.0, 1.0)
        : (allocated > 0 ? 1.0 : 0.0);
    final diff = allocated - monthlyNeed;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Траты'),
        actions: [
          CurrencyPickerButton(controller: controller),
          const SizedBox(width: 6),
          IconButton.filledTonal(
            tooltip: 'Добавить трату',
            style: IconButton.styleFrom(
              backgroundColor: c.primary,
              foregroundColor: c.onPrimary,
              minimumSize: const Size(38, 38),
            ),
            onPressed: () => showExpenseEditorSheet(
              context,
              controller: controller,
              defaultRecurring: _filter != _SpendFilter.once,
            ),
            icon: const Icon(Icons.add_rounded, size: 20),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
        children: [
          // Plain-language helper matching Home
          Text(
            'Здесь постоянные расходы (еда, жильё, счета) и разовые покупки. Когда добавляешь доход, доля «на жизнь» попадает прямо сюда.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 12),

          // 1. SIGNATURE MONTHLY EXPENSES POOL CARD (answers user's exact question!)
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
                      Expanded(
                        child: Text(
                          'На расходы в этом месяце',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ),
                      const InfoHelpButton(
                        topic: HelpTopic.autoSplit,
                        size: 17,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      monthlyNeed > 0
                          ? '${AppFormatters.money(allocated, cur)} из ${AppFormatters.money(monthlyNeed, cur)}'
                          : AppFormatters.money(allocated, cur),
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(99),
                    child: LinearProgressIndicator(
                      value: poolProgress,
                      minHeight: 8,
                      backgroundColor: c.cardTint,
                      color: monthlyNeed > 0 && allocated >= monthlyNeed
                          ? c.success
                          : (allocated > 0 ? c.goldBar : c.teal),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    monthlyNeed == 0 && allocated == 0
                        ? 'Добавь доход или постоянные траты — здесь появится баланс месяца.'
                        : monthlyNeed == 0
                            ? 'Отложено из доходов в этом месяце.'
                            : diff >= 0
                                ? 'На месяц хватает! Свободный остаток: +${AppFormatters.money(diff, cur)}.'
                                : 'Чтобы закрыть все месячные траты, нужно ещё ${AppFormatters.money(-diff, cur)}.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  if (closedOnce > 0 || unpaidCount > 0) ...[
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        if (closedOnce > 0)
                          _MiniBadge(
                            text:
                                'Закрыто разовых: ${AppFormatters.moneyCompact(closedOnce, cur)}',
                            bg: c.primaryContainer,
                            fg: c.primary,
                          ),
                        if (unpaidCount > 0)
                          _MiniBadge(
                            text: 'Не закрыто разовых: $unpaidCount',
                            bg: c.warmContainer,
                            fg: c.warmAccent,
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // 2. Simple Tax Card
          Material(
            color: c.card,
            borderRadius: BorderRadius.circular(20),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        'Налог',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const InfoHelpButton(
                        topic: HelpTopic.taxRegime,
                        size: 16,
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: c.tealContainer,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${(plan.taxRate * 100).round()}%',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                            color: c.teal,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final regime in TaxRegime.values)
                        ChoiceChip(
                          label: Text(
                            switch (regime) {
                              TaxRegime.none => 'Без налога',
                              TaxRegime.npd6 => 'Самозанятый 6%',
                              TaxRegime.ndfl13 => 'Зарплата 13%',
                              TaxRegime.custom => 'Свой',
                            },
                          ),
                          selected: settings.taxRegime == regime,
                          onSelected: (_) => controller.setTaxRegime(regime),
                        ),
                    ],
                  ),
                  if (settings.taxRegime == TaxRegime.custom)
                    Slider(
                      value: settings.customTaxRate.clamp(0.0, 0.50),
                      min: 0.0,
                      max: 0.50,
                      divisions: 50,
                      onChanged: (v) => controller.setTaxRegime(
                        TaxRegime.custom,
                        customRate: v,
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // 3. Filter Pills
          Wrap(
            spacing: 6,
            children: [
              ChoiceChip(
                label: const Text('Все'),
                selected: _filter == _SpendFilter.all,
                onSelected: (_) => setState(() => _filter = _SpendFilter.all),
              ),
              ChoiceChip(
                label: const Text('Каждый месяц'),
                selected: _filter == _SpendFilter.monthly,
                onSelected: (_) =>
                    setState(() => _filter = _SpendFilter.monthly),
              ),
              ChoiceChip(
                label: const Text('Разовые'),
                selected: _filter == _SpendFilter.once,
                onSelected: (_) => setState(() => _filter = _SpendFilter.once),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // 4. Plain Guide when Empty OR Clean List
          if (filtered.isEmpty)
            Material(
              color: c.card,
              borderRadius: BorderRadius.circular(20),
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Трат пока нет',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '1. Добавь постоянные расходы (аренда, еда, связь).\n'
                      '2. Разовые покупки помечаются отдельно — при добавлении дохода мы спросим, закрыть ли их.\n'
                      '3. Вверху всегда видно, сколько уже отложено на расходы.',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            height: 1.5,
                          ),
                    ),
                    const SizedBox(height: 14),
                    FilledButton(
                      onPressed: () => showExpenseEditorSheet(
                        context,
                        controller: controller,
                        defaultRecurring: _filter != _SpendFilter.once,
                      ),
                      child: const Text('+ Добавить трату'),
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
              child: Column(
                children: [
                  for (int i = 0; i < filtered.length; i++) ...[
                    _SpendRow(item: filtered[i], controller: controller),
                    if (i < filtered.length - 1)
                      Divider(height: 1, indent: 60, color: c.border),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _MiniBadge extends StatelessWidget {
  const _MiniBadge({
    required this.text,
    required this.bg,
    required this.fg,
  });

  final String text;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          color: fg,
        ),
      ),
    );
  }
}

class _SpendRow extends StatelessWidget {
  const _SpendRow({required this.item, required this.controller});
  final ExpenseItem item;
  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final c = context.pocket;
    final cur = controller.activeCurrency;
    final converted = controller.convertToActive(item.amount, item.currency);

    return InkWell(
      onTap: () => showExpenseEditorSheet(
        context,
        controller: controller,
        existing: item,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: item.isPaid ? c.primaryContainer : c.cardTint,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    item.isPaid ? Icons.check_rounded : item.category.icon,
                    size: 17,
                    color: item.isPaid ? c.primary : c.textSecondary,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w600,
                          color: item.isPaid ? c.textSecondary : c.textPrimary,
                          decoration: item.isPaid
                              ? TextDecoration.lineThrough
                              : TextDecoration.none,
                        ),
                      ),
                      Text(
                        item.isRecurring
                            ? 'Каждый месяц'
                            : 'Разовая · ${AppFormatters.dayMonth(item.date)}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  AppFormatters.money(converted, cur),
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: item.isPaid ? c.textSecondary : c.textPrimary,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
            if (!item.isRecurring) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  const SizedBox(width: 44),
                  _MiniBadge(
                    text: item.isPaid ? '✓ Закрыта' : 'Не закрыта',
                    bg: item.isPaid ? c.primaryContainer : c.warmContainer,
                    fg: item.isPaid ? c.primary : c.warmAccent,
                  ),
                  const Spacer(),
                  TextButton(
                    style: TextButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                      minimumSize: const Size(44, 30),
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                    ),
                    onPressed: () => controller.toggleExpensePaid(item.id),
                    child: Text(
                      item.isPaid ? 'Вернуть' : 'Закрыть',
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
