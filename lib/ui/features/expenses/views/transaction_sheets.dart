import 'package:material_ui/material_ui.dart';

import '../../../../domain/calculators/finance_calculator.dart';
import '../../../../domain/models/app_currency.dart';
import '../../../../domain/models/expense_item.dart';
import '../../../../domain/models/financial_goal.dart';
import '../../../core/app_controller.dart';
import '../../../core/app_theme.dart';
import '../../../core/formatters.dart';

/// Top up (or gently withdraw from) a goal or Заначка.
Future<void> showDepositSheet(
  BuildContext context, {
  required AppController controller,
  required FinancialGoal goal,
  bool initialWithdraw = false,
  double? prefillAmount,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: context.pocket.card,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => _DepositSheet(
      controller: controller,
      goal: goal,
      initialWithdraw: initialWithdraw,
      prefillAmount: prefillAmount,
    ),
  );
}

class _DepositSheet extends StatefulWidget {
  const _DepositSheet({
    required this.controller,
    required this.goal,
    required this.initialWithdraw,
    this.prefillAmount,
  });

  final AppController controller;
  final FinancialGoal goal;
  final bool initialWithdraw;
  final double? prefillAmount;

  @override
  State<_DepositSheet> createState() => _DepositSheetState();
}

class _DepositSheetState extends State<_DepositSheet> {
  final _amountCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  late AppCurrency _currency;
  late bool _isWithdraw;
  String? _error;

  @override
  void initState() {
    super.initState();
    _currency = widget.controller.activeCurrency;
    _isWithdraw = widget.initialWithdraw;
    final prefill = widget.prefillAmount;
    if (prefill != null && prefill > 0) {
      _amountCtrl.text = prefill >= 10
          ? prefill.round().toString()
          : prefill.toStringAsFixed(2);
    }
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  void _applyQuickAmount(double val) {
    _amountCtrl.text = val.round().toString();
    setState(() => _error = null);
  }

  Future<void> _submit() async {
    final amount = AppFormatters.parseAmount(_amountCtrl.text);
    if (amount == null || amount <= 0) {
      setState(() => _error = 'Введи сумму больше нуля');
      return;
    }

    if (_isWithdraw) {
      await widget.controller.withdrawFromGoal(
        goalId: widget.goal.id,
        amount: amount,
        currency: _currency,
        note: _noteCtrl.text,
      );
    } else {
      await widget.controller.depositToGoal(
        goalId: widget.goal.id,
        amount: amount,
        currency: _currency,
        note: _noteCtrl.text,
      );
    }
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.pocket;
    final presets = _currency == AppCurrency.usd || _currency == AppCurrency.cny
        ? [20.0, 50.0, 100.0, 300.0]
        : _currency == AppCurrency.tjs
            ? [100.0, 300.0, 500.0, 1000.0]
            : _currency == AppCurrency.uzs || _currency == AppCurrency.krw
                ? [50000.0, 100000.0, 300000.0, 1000000.0]
                : [1000.0, 5000.0, 10000.0, 25000.0];

    final currentConv = widget.controller.convertCurrency(
      widget.goal.savedAmount,
      from: widget.goal.currency,
      to: _currency,
    );

    return Padding(
      padding: EdgeInsets.fromLTRB(18, 2, 18, sheetBottomPadding(context)),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _isWithdraw ? 'Снять из «${widget.goal.title}»' : 'Пополнить «${widget.goal.title}»',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 3),
            Text(
              'Сейчас накоплено: ${AppFormatters.money(currentConv, _currency)}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: [
                ChoiceChip(
                  label: const Text('Пополнить'),
                  selected: !_isWithdraw,
                  onSelected: (_) => setState(() => _isWithdraw = false),
                ),
                ChoiceChip(
                  label: const Text('Снять'),
                  selected: _isWithdraw,
                  onSelected: (_) => setState(() => _isWithdraw = true),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextField(
                    controller: _amountCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                    decoration: InputDecoration(
                      labelText: 'Сумма',
                      hintText: '0',
                      errorText: _error,
                      suffixText: _currency.symbol,
                    ),
                    onChanged: (_) => setState(() => _error = null),
                  ),
                ),
                const SizedBox(width: 8),
                _CurrencyDropdown(
                  value: _currency,
                  onChanged: (v) => setState(() => _currency = v),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final p in presets)
                  ActionChip(
                    label: Text(AppFormatters.money(p, _currency)),
                    onPressed: () => _applyQuickAmount(p),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _noteCtrl,
              decoration: InputDecoration(
                labelText: 'Заметка (необязательно)',
                hintText: _isWithdraw ? 'На что понадобилось' : 'Откуда деньги',
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: _isWithdraw ? c.cardTint : c.primary,
                foregroundColor: _isWithdraw ? c.textPrimary : c.onPrimary,
              ),
              onPressed: _submit,
              child: Text(_isWithdraw ? 'Обновить сумму' : 'Отложить'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Add income with LIVE auto-distribution AND warning/closing of unpaid one-time expenses.
Future<void> showIncomeSheet(
  BuildContext context, {
  required AppController controller,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: context.pocket.card,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => _IncomeSheet(controller: controller),
  );
}

class _IncomeSheet extends StatefulWidget {
  const _IncomeSheet({required this.controller});
  final AppController controller;

  @override
  State<_IncomeSheet> createState() => _IncomeSheetState();
}

class _IncomeSheetState extends State<_IncomeSheet> {
  final _titleCtrl = TextEditingController(text: 'Доход');
  final _amountCtrl = TextEditingController();
  late AppCurrency _currency;
  bool _applySplit = true;
  final Set<String> _selectedCloseIds = {};
  String? _error;

  @override
  void initState() {
    super.initState();
    _currency = widget.controller.activeCurrency;
    // Leave unpaid one-time expenses visible as a clear warning so user chooses explicitly.
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _amountCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final amount = AppFormatters.parseAmount(_amountCtrl.text);
    if (amount == null || amount <= 0) {
      setState(() => _error = 'Введи сумму дохода');
      return;
    }

    await widget.controller.addIncomeWithAutoSplit(
      title: _titleCtrl.text,
      amount: amount,
      currency: _currency,
      applyAutoSplit: _applySplit,
      closeOneTimeExpenseIds: _selectedCloseIds.toList(),
    );
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.pocket;
    final s = widget.controller.settings;
    final unpaid = widget.controller.unpaidOneTimeExpenses;
    final parsed = AppFormatters.parseAmount(_amountCtrl.text) ?? 0;

    double closedTotal = 0.0;
    for (final exp in unpaid) {
      if (_selectedCloseIds.contains(exp.id)) {
        closedTotal += widget.controller.convertCurrency(
          exp.amount,
          from: exp.currency,
          to: _currency,
        );
      }
    }
    final remainingAfterClose = (parsed - closedTotal).clamp(0.0, parsed);

    final split = FinanceCalculator.splitIncome(
      amount: remainingAfterClose,
      mainGoalPct: s.splitMainGoalPct,
      emergencyPct: s.splitEmergencyPct,
      expensesPct: s.splitExpensesPct,
    );

    return Padding(
      padding: EdgeInsets.fromLTRB(18, 2, 18, sheetBottomPadding(context)),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Новый доход',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 3),
            Text(
              'Часть сразу пойдёт в «Траты», часть — в цель и заначку.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _titleCtrl,
              decoration: const InputDecoration(
                labelText: 'Откуда деньги',
                hintText: 'Зарплата, подработка...',
              ),
            ),
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextField(
                    controller: _amountCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                    decoration: InputDecoration(
                      labelText: 'Сколько получил на руки',
                      hintText: '100 000',
                      errorText: _error,
                      suffixText: _currency.symbol,
                    ),
                    onChanged: (_) => setState(() => _error = null),
                  ),
                ),
                const SizedBox(width: 8),
                _CurrencyDropdown(
                  value: _currency,
                  onChanged: (v) => setState(() => _currency = v),
                ),
              ],
            ),

            // Warning prompt for unpaid one-time expenses!
            if (unpaid.isNotEmpty) ...[
              const SizedBox(height: 12),
              Material(
                color: c.warmContainer,
                borderRadius: BorderRadius.circular(16),
                clipBehavior: Clip.antiAlias,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.warning_amber_rounded,
                            size: 18,
                            color: c.warmAccent,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              'Есть незакрытые разовые траты (${unpaid.length})',
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                color: c.textPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'Отметь галочкой — часть дохода сразу закроет их.',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 6),
                      for (final exp in unpaid) ...[
                        Builder(
                          builder: (_) {
                            final expAmt = widget.controller.convertCurrency(
                              exp.amount,
                              from: exp.currency,
                              to: _currency,
                            );
                            final checked = _selectedCloseIds.contains(exp.id);
                            return CheckboxListTile(
                              dense: true,
                              contentPadding: EdgeInsets.zero,
                              controlAffinity: ListTileControlAffinity.leading,
                              value: checked,
                              onChanged: (val) {
                                setState(() {
                                  if (val == true) {
                                    _selectedCloseIds.add(exp.id);
                                  } else {
                                    _selectedCloseIds.remove(exp.id);
                                  }
                                });
                              },
                              title: Text(
                                exp.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              secondary: Text(
                                AppFormatters.money(expAmt, _currency),
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                  fontFeatures: [FontFeature.tabularFigures()],
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],

            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: _applySplit,
              onChanged: (val) => setState(() => _applySplit = val),
              title: const Text(
                'Разделить остаток автоматически',
                style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700),
              ),
              subtitle: Text(
                '${s.splitMainGoalPct}% мечта · ${s.splitEmergencyPct}% заначка · ${s.splitExpensesPct}% на жизнь',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),

            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: c.cardTint,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                children: [
                  if (closedTotal > 0) ...[
                    _SplitLine(
                      label: 'Закроет разовые траты',
                      value: '−${AppFormatters.money(closedTotal, _currency)}',
                      color: c.warmAccent,
                    ),
                    Divider(height: 12, color: c.border),
                  ],
                  if (_applySplit) ...[
                    _SplitLine(
                      label: 'В мечту (${split.mainGoalPct}%)',
                      value: AppFormatters.money(split.mainGoalAmount, _currency),
                      color: c.primary,
                    ),
                    const SizedBox(height: 5),
                    _SplitLine(
                      label: 'В заначку (${split.emergencyPct}%)',
                      value:
                          AppFormatters.money(split.emergencyAmount, _currency),
                      color: c.teal,
                    ),
                    const SizedBox(height: 5),
                    _SplitLine(
                      label: 'В «Траты» на жизнь (${split.expensesPct}%)',
                      value:
                          AppFormatters.money(split.expensesAmount, _currency),
                      color: c.success,
                    ),
                  ] else
                    _SplitLine(
                      label: 'В «Траты» на жизнь',
                      value: AppFormatters.money(remainingAfterClose, _currency),
                      color: c.success,
                    ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            FilledButton(
              onPressed: _submit,
              child: Text(
                _selectedCloseIds.isNotEmpty
                    ? 'Записать и закрыть (${_selectedCloseIds.length})'
                    : 'Записать доход',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SplitLine extends StatelessWidget {
  const _SplitLine({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
        const SizedBox(width: 8),
        Text(
          value,
          style: const TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
            fontFeatures: [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}

/// Add or edit a monthly or one-time expense.
Future<void> showExpenseEditorSheet(
  BuildContext context, {
  required AppController controller,
  ExpenseItem? existing,
  bool defaultRecurring = true,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: context.pocket.card,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => _ExpenseEditorSheet(
      controller: controller,
      existing: existing,
      defaultRecurring: defaultRecurring,
    ),
  );
}

class _ExpenseEditorSheet extends StatefulWidget {
  const _ExpenseEditorSheet({
    required this.controller,
    this.existing,
    required this.defaultRecurring,
  });

  final AppController controller;
  final ExpenseItem? existing;
  final bool defaultRecurring;

  @override
  State<_ExpenseEditorSheet> createState() => _ExpenseEditorSheetState();
}

class _ExpenseEditorSheetState extends State<_ExpenseEditorSheet> {
  late final TextEditingController _titleCtrl;
  late final TextEditingController _amountCtrl;
  late AppCurrency _currency;
  late ExpenseCategory _category;
  late bool _isRecurring;
  late bool _isPaid;
  late DateTime _date;
  String? _error;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _titleCtrl = TextEditingController(text: e?.title ?? '');
    _amountCtrl = TextEditingController(
      text: e == null
          ? ''
          : e.amount == e.amount.roundToDouble()
              ? e.amount.round().toString()
              : e.amount.toString(),
    );
    _currency = e?.currency ?? widget.controller.activeCurrency;
    _category = e?.category ?? ExpenseCategory.food;
    _isRecurring = e?.isRecurring ?? widget.defaultRecurring;
    _isPaid = e?.isPaid ?? false;
    _date = e?.date ?? DateTime.now();
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _amountCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final title = _titleCtrl.text.trim();
    final amount = AppFormatters.parseAmount(_amountCtrl.text);
    if (title.isEmpty) {
      setState(() => _error = 'Напиши название траты');
      return;
    }
    if (amount == null || amount <= 0) {
      setState(() => _error = 'Введи сумму больше нуля');
      return;
    }

    final item = ExpenseItem(
      id: widget.existing?.id ?? 'exp_${DateTime.now().microsecondsSinceEpoch}',
      title: title,
      amount: amount,
      currency: _currency,
      category: _category,
      isRecurring: _isRecurring,
      date: _date,
      isPaid: _isRecurring ? false : _isPaid,
      paidDate: !_isRecurring && _isPaid
          ? (widget.existing?.paidDate ?? DateTime.now())
          : null,
    );
    await widget.controller.saveExpense(item);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.pocket;
    final isEditing = widget.existing != null;

    return Padding(
      padding: EdgeInsets.fromLTRB(18, 2, 18, sheetBottomPadding(context)),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    isEditing ? 'Изменить трату' : 'Новая трата',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                if (isEditing)
                  IconButton(
                    tooltip: 'Удалить',
                    onPressed: () async {
                      await widget.controller.deleteExpense(widget.existing!.id);
                      if (context.mounted) Navigator.of(context).pop();
                    },
                    icon: Icon(Icons.delete_outline_rounded, color: c.danger),
                  ),
              ],
            ),
            Text(
              _isRecurring
                  ? 'Повторяется каждый месяц — входит в план на жизнь.'
                  : 'Покупка один раз — можно закрыть из дохода.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: [
                ChoiceChip(
                  label: const Text('Каждый месяц'),
                  selected: _isRecurring,
                  onSelected: (_) => setState(() => _isRecurring = true),
                ),
                ChoiceChip(
                  label: const Text('Один раз'),
                  selected: !_isRecurring,
                  onSelected: (_) => setState(() => _isRecurring = false),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _titleCtrl,
              decoration: const InputDecoration(
                labelText: 'На что',
                hintText: 'Аренда, еда, подарок...',
              ),
              onChanged: (_) => setState(() => _error = null),
            ),
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextField(
                    controller: _amountCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                    decoration: InputDecoration(
                      labelText: 'Сумма',
                      suffixText: _currency.symbol,
                      errorText: _error,
                    ),
                    onChanged: (_) => setState(() => _error = null),
                  ),
                ),
                const SizedBox(width: 8),
                _CurrencyDropdown(
                  value: _currency,
                  onChanged: (v) => setState(() => _currency = v),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final cat in ExpenseCategory.values)
                  ChoiceChip(
                    avatar: Icon(cat.icon, size: 16),
                    label: Text(cat.label),
                    selected: _category == cat,
                    onSelected: (_) => setState(() => _category = cat),
                  ),
              ],
            ),
            if (!_isRecurring) ...[
              const SizedBox(height: 6),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: _isPaid,
                onChanged: (val) => setState(() => _isPaid = val),
                title: const Text(
                  'Уже оплачена (закрыта)',
                  style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600),
                ),
              ),
            ],
            const SizedBox(height: 14),
            FilledButton(
              onPressed: _submit,
              child: Text(isEditing ? 'Сохранить' : 'Добавить'),
            ),
          ],
        ),
      ),
    );
  }
}

class _CurrencyDropdown extends StatelessWidget {
  const _CurrencyDropdown({required this.value, required this.onChanged});
  final AppCurrency value;
  final ValueChanged<AppCurrency> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonHideUnderline(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
        decoration: BoxDecoration(
          color: context.pocket.cardTint,
          borderRadius: BorderRadius.circular(14),
        ),
        child: DropdownButton<AppCurrency>(
          value: value,
          items: AppCurrency.values
              .map(
                (cur) => DropdownMenuItem(
                  value: cur,
                  child: Text(
                    cur.code,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              )
              .toList(),
          onChanged: (val) {
            if (val != null) onChanged(val);
          },
        ),
      ),
    );
  }
}
