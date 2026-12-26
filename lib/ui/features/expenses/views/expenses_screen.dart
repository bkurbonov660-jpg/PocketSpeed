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

/// Ultra-simple Spend & Tax screen («Траты») in Finora v3.0 language.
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

    final filtered = switch (_filter) {
      _SpendFilter.all => controller.expenses,
      _SpendFilter.monthly => controller.recurringExpenses,
      _SpendFilter.once => controller.oneTimeExpenses,
    };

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
            ),
            onPressed: () => showExpenseEditorSheet(
              context,
              controller: controller,
              defaultRecurring: _filter != _SpendFilter.once,
            ),
            icon: const Icon(Icons.add_rounded, size: 22),
          ),
          const SizedBox(width: 14),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 112),
        children: [
          // 1. Clean hero total right on canvas
          Text(
            'На жизнь в месяц',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              AppFormatters.money(plan.recurringExpensesMonthly, cur),
              style: Theme.of(context).textTheme.displayMedium,
            ),
          ),
          if (plan.oneTimeExpensesThisMonth > 0) ...[
            const SizedBox(height: 4),
            Text(
              'Разовые покупки в этом месяце: ${AppFormatters.money(plan.oneTimeExpensesThisMonth, cur)}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
          const SizedBox(height: 20),

          // 2. Simple Tax Block (plain human words!)
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: c.card,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'Налог',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const InfoHelpButton(topic: HelpTopic.taxRegime, size: 17),
                    const Spacer(),
                    Text(
                      '${(plan.taxRate * 100).round()}%',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: c.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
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
                if (settings.taxRegime == TaxRegime.custom) ...[
                  const SizedBox(height: 6),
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
              ],
            ),
          ),
          const SizedBox(height: 20),

          // 3. Simple pill filter
          Wrap(
            spacing: 8,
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
          const SizedBox(height: 12),

          // 4. Clean expense rows inside borderless tonal slab
          if (filtered.isEmpty)
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: c.card,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                children: [
                  Text(
                    'Здесь пока пусто',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Добавь аренду, еду или подписки — мы сразу пересчитаем план.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 14),
                  OutlinedButton(
                    onPressed: () => showExpenseEditorSheet(
                      context,
                      controller: controller,
                      defaultRecurring: _filter != _SpendFilter.once,
                    ),
                    child: const Text('+ Добавить трату'),
                  ),
                ],
              ),
            )
          else
            Material(
              color: c.card,
              borderRadius: BorderRadius.circular(24),
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  for (int i = 0; i < filtered.length; i++) ...[
                    _SpendRow(item: filtered[i], controller: controller),
                    if (i < filtered.length - 1)
                      Divider(height: 1, indent: 64, color: c.border),
                  ],
                ],
              ),
            ),
        ],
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
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: c.cardTint,
                shape: BoxShape.circle,
              ),
              child: Icon(item.category.icon, size: 19, color: c.textSecondary),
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
                      fontSize: 15.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    item.isRecurring
                        ? 'Каждый месяц'
                        : AppFormatters.dayMonth(item.date),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            Text(
              AppFormatters.money(converted, cur),
              style: const TextStyle(
                fontSize: 15.5,
                fontWeight: FontWeight.w700,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
