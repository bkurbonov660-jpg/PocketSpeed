import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/expense_item.dart';
import '../../../../domain/models/tax_regime.dart';
import '../../../core/app_controller.dart';
import '../../../core/app_theme.dart';
import '../../../core/formatters.dart';
import '../../../core/widgets/category_donut_chart.dart';
import '../../../core/widgets/currency_chip_bar.dart';
import 'transaction_sheets.dart';

enum _ExpenseFilter { all, recurring, oneTime }

class ExpensesScreen extends StatefulWidget {
  const ExpensesScreen({super.key, required this.controller});

  final AppController controller;

  @override
  State<ExpensesScreen> createState() => _ExpensesScreenState();
}

class _ExpensesScreenState extends State<ExpensesScreen> {
  _ExpenseFilter _filter = _ExpenseFilter.all;

  @override
  Widget build(BuildContext context) {
    final c = context.pocket;
    final controller = widget.controller;
    final cur = controller.activeCurrency;
    final plan = controller.plan;
    final settings = controller.settings;

    final filtered = switch (_filter) {
      _ExpenseFilter.all => controller.expenses,
      _ExpenseFilter.recurring => controller.recurringExpenses,
      _ExpenseFilter.oneTime => controller.oneTimeExpenses,
    };

    // Group recurring expenses by category for donut chart.
    final categoryTotals = <ExpenseCategory, double>{};
    for (final exp in controller.recurringExpenses) {
      final conv = controller.convertToActive(exp.amount, exp.currency);
      categoryTotals[exp.category] = (categoryTotals[exp.category] ?? 0) + conv;
    }
    final sortedCategories = categoryTotals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final segments = [
      for (final entry in sortedCategories)
        DonutSegment(
          label: entry.key.label,
          value: entry.value,
          color: Color(entry.key.colorValue),
        ),
    ];

    final taxPct = (plan.taxRate * 100).round();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Расходы и налоги'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                minimumSize: const Size(48, 42),
                padding: const EdgeInsets.symmetric(horizontal: 14),
              ),
              onPressed: () => showExpenseEditorSheet(
                context,
                controller: controller,
                defaultRecurring: _filter != _ExpenseFilter.oneTime,
              ),
              icon: const Icon(Icons.add_rounded, size: 20),
              label: const Text('Трата'),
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
                // 1. Tax Regime & Gross Income Formula Card
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.calculate_rounded,
                                color: c.primary, size: 24),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Налоговый режим',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                            ),
                            Text(
                              '$taxPct%',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                                color: c.primary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final regime in TaxRegime.values)
                              ChoiceChip(
                                label: Text(regime.shortLabel),
                                selected: settings.taxRegime == regime,
                                onSelected: (_) =>
                                    controller.setTaxRegime(regime),
                              ),
                          ],
                        ),
                        if (settings.taxRegime == TaxRegime.custom) ...[
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: Slider(
                                  value: settings.customTaxRate
                                      .clamp(0.0, 0.50),
                                  min: 0.0,
                                  max: 0.50,
                                  divisions: 50,
                                  label:
                                      '${(settings.customTaxRate * 100).round()}%',
                                  onChanged: (val) => controller.setTaxRegime(
                                    TaxRegime.custom,
                                    customRate: val,
                                  ),
                                ),
                              ),
                              SizedBox(
                                width: 52,
                                child: Text(
                                  '${(settings.customTaxRate * 100).round()}%',
                                  textAlign: TextAlign.end,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                        const SizedBox(height: 12),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: c.primaryContainer,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Формула: (Цель + Резерв + Расходы) / (1 − $taxPct%)',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: c.primary,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Чистыми нужно: ${AppFormatters.money(plan.totalNetNeededMonthly, cur)}/мес',
                                style: TextStyle(
                                  fontSize: 15,
                                  color: c.textPrimary,
                                ),
                              ),
                              Text(
                                'До налога нужно: ${AppFormatters.money(plan.totalGrossNeededMonthly, cur)}/мес',
                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w900,
                                  color: c.primary,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // 2. Donut Chart Summary Card
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Структура регулярных расходов',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 16),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            CategoryDonutChart(
                              segments: segments,
                              centerTitle: AppFormatters.moneyCompact(
                                plan.recurringExpensesMonthly,
                                cur,
                              ),
                              centerSubtitle: 'в месяц',
                              trackColor: c.cardTint,
                              textColor: c.textPrimary,
                              subTextColor: c.textSecondary,
                              size: 138,
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: sortedCategories.isEmpty
                                  ? Text(
                                      'Добавьте аренду, продукты или подписки — покажем наглядный баланс.',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall,
                                    )
                                  : Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        for (final entry
                                            in sortedCategories.take(5))
                                          Padding(
                                            padding: const EdgeInsets.symmetric(
                                              vertical: 4,
                                            ),
                                            child: Row(
                                              children: [
                                                Container(
                                                  width: 10,
                                                  height: 10,
                                                  decoration: BoxDecoration(
                                                    color: Color(
                                                      entry.key.colorValue,
                                                    ),
                                                    shape: BoxShape.circle,
                                                  ),
                                                ),
                                                const SizedBox(width: 8),
                                                Expanded(
                                                  child: Text(
                                                    entry.key.label,
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: Theme.of(context)
                                                        .textTheme
                                                        .bodySmall,
                                                  ),
                                                ),
                                                Text(
                                                  AppFormatters.moneyCompact(
                                                    entry.value,
                                                    cur,
                                                  ),
                                                  style: const TextStyle(
                                                    fontSize: 13,
                                                    fontWeight: FontWeight.w800,
                                                    fontFeatures: [
                                                      FontFeature
                                                          .tabularFigures(),
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                      ],
                                    ),
                            ),
                          ],
                        ),
                        if (plan.oneTimeExpensesThisMonth > 0) ...[
                          const SizedBox(height: 12),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: c.cardTint,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              'Разовые траты в этом месяце: ${AppFormatters.money(plan.oneTimeExpensesThisMonth, cur)}',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),

                // 3. Quick Income button & Filter
                Row(
                  children: [
                    Expanded(
                      child: SegmentedButton<_ExpenseFilter>(
                        showSelectedIcon: false,
                        segments: const [
                          ButtonSegment(
                            value: _ExpenseFilter.all,
                            label: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text('Все'),
                            ),
                          ),
                          ButtonSegment(
                            value: _ExpenseFilter.recurring,
                            label: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text('Регулярные'),
                            ),
                          ),
                          ButtonSegment(
                            value: _ExpenseFilter.oneTime,
                            label: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text('Разовые'),
                            ),
                          ),
                        ],
                        selected: {_filter},
                        onSelectionChanged: (sel) =>
                            setState(() => _filter = sel.first),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                if (filtered.isEmpty)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        children: [
                          Icon(
                            Icons.receipt_long_rounded,
                            size: 42,
                            color: c.textSecondary,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'В этом разделе пока пусто',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 12),
                          OutlinedButton.icon(
                            onPressed: () => showExpenseEditorSheet(
                              context,
                              controller: controller,
                              defaultRecurring:
                                  _filter != _ExpenseFilter.oneTime,
                            ),
                            icon: const Icon(Icons.add_rounded),
                            label: const Text('Добавить расход'),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  Card(
                    child: Column(
                      children: [
                        for (int i = 0; i < filtered.length; i++) ...[
                          _ExpenseRow(
                            item: filtered[i],
                            controller: controller,
                          ),
                          if (i < filtered.length - 1)
                            Divider(height: 1, indent: 68, color: c.border),
                        ],
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ExpenseRow extends StatelessWidget {
  const _ExpenseRow({
    required this.item,
    required this.controller,
  });

  final ExpenseItem item;
  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final c = context.pocket;
    final cur = controller.activeCurrency;
    final converted = controller.convertToActive(item.amount, item.currency);
    final catColor = Color(item.category.colorValue);

    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () => showExpenseEditorSheet(
        context,
        controller: controller,
        existing: item,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: catColor.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(item.category.icon, color: catColor, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    item.isRecurring
                        ? '${item.category.label} • ежемесячно'
                        : '${item.category.label} • ${AppFormatters.dayMonth(item.date)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  AppFormatters.money(converted, cur),
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: c.textPrimary,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                if (item.currency != cur)
                  Text(
                    AppFormatters.money(item.amount, item.currency),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
