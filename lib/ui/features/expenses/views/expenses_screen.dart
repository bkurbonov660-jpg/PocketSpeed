import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/expense_item.dart';
import '../../../../domain/models/tax_regime.dart';
import '../../../core/app_controller.dart';
import '../../../core/app_theme.dart';
import '../../../core/formatters.dart';
import '../../../core/widgets/category_donut_chart.dart';
import '../../../core/widgets/currency_picker_button.dart';
import '../../../core/widgets/help_sheet.dart';
import 'transaction_sheets.dart';

enum _ExpenseFilter { all, recurring, oneTime }

/// Classic, understated Expenses & Tax Calculator screen.
class ExpensesScreen extends StatefulWidget {
  const ExpensesScreen({super.key, required this.controller});

  final AppController controller;

  @override
  State<ExpensesScreen> createState() => _ExpensesScreenState();
}

class _ExpensesScreenState extends State<ExpensesScreen> {
  _ExpenseFilter _filter = _ExpenseFilter.all;
  bool _showChart = false;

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

    final categoryTotals = <ExpenseCategory, double>{};
    for (final exp in controller.recurringExpenses) {
      final conv = controller.convertToActive(exp.amount, exp.currency);
      categoryTotals[exp.category] = (categoryTotals[exp.category] ?? 0) + conv;
    }
    final sortedCategories = categoryTotals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    // Restrained monochromatic cool ramp for chart segments.
    const chartPalette = [
      Color(0xFF164B68),
      Color(0xFF1F696B),
      Color(0xFF3E7C94),
      Color(0xFF5A94A6),
      Color(0xFF7FAAB8),
      Color(0xFFA2C2CE),
    ];

    final segments = [
      for (int i = 0; i < sortedCategories.length; i++)
        DonutSegment(
          label: sortedCategories[i].key.label,
          value: sortedCategories[i].value,
          color: chartPalette[i % chartPalette.length],
        ),
    ];

    final taxPct = (plan.taxRate * 100).round();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Расходы'),
        actions: [
          CurrencyPickerButton(controller: controller),
          IconButton(
            tooltip: 'Добавить расход',
            icon: Icon(Icons.add_rounded, color: c.primary),
            onPressed: () => showExpenseEditorSheet(
              context,
              controller: controller,
              defaultRecurring: _filter != _ExpenseFilter.oneTime,
            ),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          // 1. Clean Summary & Tax Regime Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Регулярные расходы в месяц',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ),
                      const InfoHelpButton(topic: HelpTopic.taxRegime, size: 18),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    AppFormatters.money(plan.recurringExpensesMonthly, cur),
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  if (plan.oneTimeExpensesThisMonth > 0)
                    Text(
                      'Разовые в этом месяце: ${AppFormatters.money(plan.oneTimeExpensesThisMonth, cur)}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  const SizedBox(height: 14),
                  Divider(height: 1, color: c.border),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Text(
                        'Налоговый режим',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const Spacer(),
                      Text(
                        '$taxPct%',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: c.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      for (final regime in TaxRegime.values)
                        ChoiceChip(
                          label: Text(regime.shortLabel),
                          selected: settings.taxRegime == regime,
                          onSelected: (_) => controller.setTaxRegime(regime),
                        ),
                    ],
                  ),
                  if (settings.taxRegime == TaxRegime.custom) ...[
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(
                          child: Slider(
                            value: settings.customTaxRate.clamp(0.0, 0.50),
                            min: 0.0,
                            max: 0.50,
                            divisions: 50,
                            onChanged: (val) => controller.setTaxRegime(
                              TaxRegime.custom,
                              customRate: val,
                            ),
                          ),
                        ),
                        SizedBox(
                          width: 44,
                          child: Text(
                            '${(settings.customTaxRate * 100).round()}%',
                            textAlign: TextAlign.end,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Итого до налога: ${AppFormatters.money(plan.totalGrossNeededMonthly, cur)}/мес',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: c.textPrimary,
                          ),
                        ),
                      ),
                      TextButton(
                        style: TextButton.styleFrom(
                          visualDensity: VisualDensity.compact,
                        ),
                        onPressed: () =>
                            setState(() => _showChart = !_showChart),
                        child: Text(
                          _showChart ? 'Скрыть график' : 'Диаграмма',
                        ),
                      ),
                    ],
                  ),
                  if (_showChart) ...[
                    const SizedBox(height: 12),
                    Divider(height: 1, color: c.border),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        CategoryDonutChart(
                          segments: segments,
                          centerTitle: AppFormatters.moneyCompact(
                            plan.recurringExpensesMonthly,
                            cur,
                          ),
                          centerSubtitle: 'в мес.',
                          trackColor: c.cardTint,
                          textColor: c.textPrimary,
                          subTextColor: c.textSecondary,
                          size: 112,
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              for (int i = 0;
                                  i < sortedCategories.take(5).length;
                                  i++)
                                Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 3),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 8,
                                        height: 8,
                                        decoration: BoxDecoration(
                                          color: chartPalette[
                                              i % chartPalette.length],
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          sortedCategories[i].key.label,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodySmall,
                                        ),
                                      ),
                                      Text(
                                        AppFormatters.moneyCompact(
                                          sortedCategories[i].value,
                                          cur,
                                        ),
                                        style: const TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                          fontFeatures: [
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
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),

          // 2. Clean Filter Bar
          SegmentedButton<_ExpenseFilter>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(
                value: _ExpenseFilter.all,
                label: FittedBox(fit: BoxFit.scaleDown, child: Text('Все')),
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
                label: FittedBox(fit: BoxFit.scaleDown, child: Text('Разовые')),
              ),
            ],
            selected: {_filter},
            onSelectionChanged: (sel) => setState(() => _filter = sel.first),
          ),
          const SizedBox(height: 12),

          // 3. Classic Bank List of Expenses
          if (filtered.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Text(
                      'В этом разделе пока пусто',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton(
                      onPressed: () => showExpenseEditorSheet(
                        context,
                        controller: controller,
                        defaultRecurring: _filter != _ExpenseFilter.oneTime,
                      ),
                      child: const Text('Добавить расход'),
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
                    _ClassicExpenseRow(
                      item: filtered[i],
                      controller: controller,
                    ),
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

class _ClassicExpenseRow extends StatelessWidget {
  const _ClassicExpenseRow({required this.item, required this.controller});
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
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: c.cardTint,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(item.category.icon, size: 18, color: c.textSecondary),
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
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    item.isRecurring
                        ? '${item.category.label} · ежемесячно'
                        : '${item.category.label} · ${AppFormatters.dayMonth(item.date)}',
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
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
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
