import 'package:material_ui/material_ui.dart';

import '../../../../domain/calculators/finance_calculator.dart';
import '../../../../domain/models/app_currency.dart';
import '../../../../domain/models/expense_item.dart';
import '../../../../domain/models/financial_goal.dart';
import '../../../core/app_controller.dart';
import '../../../core/app_theme.dart';
import '../../../core/formatters.dart';

/// Opens a calm bottom sheet to top up (or gently withdraw from) a goal.
Future<void> showDepositSheet(
  BuildContext context, {
  required AppController controller,
  required FinancialGoal goal,
  bool initialWithdraw = false,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: context.pocket.card,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (_) => _DepositSheet(
      controller: controller,
      goal: goal,
      initialWithdraw: initialWithdraw,
    ),
  );
}

class _DepositSheet extends StatefulWidget {
  const _DepositSheet({
    required this.controller,
    required this.goal,
    required this.initialWithdraw,
  });

  final AppController controller;
  final FinancialGoal goal;
  final bool initialWithdraw;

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
      setState(() => _error = 'Введите сумму больше нуля');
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

    final currentConverted = widget.controller.convertCurrency(
      widget.goal.savedAmount,
      from: widget.goal.currency,
      to: _currency,
    );

    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        4,
        20,
        MediaQuery.viewInsetsOf(context).bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _isWithdraw ? 'Взять из цели' : 'Пополнить цель',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 4),
            Text(
              '«${widget.goal.title}» • уже накоплено ${AppFormatters.money(currentConverted, _currency)}',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(
                  value: false,
                  label: Text('Пополнить'),
                  icon: Icon(Icons.add_circle_outline_rounded),
                ),
                ButtonSegment(
                  value: true,
                  label: Text('Скорректировать'),
                  icon: Icon(Icons.remove_circle_outline_rounded),
                ),
              ],
              selected: {_isWithdraw},
              onSelectionChanged: (sel) =>
                  setState(() => _isWithdraw = sel.first),
            ),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextField(
                    controller: _amountCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    autofocus: true,
                    style: const TextStyle(
                      fontSize: 22,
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
                const SizedBox(width: 10),
                DropdownButtonHideUnderline(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: c.cardTint,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: c.border),
                    ),
                    child: DropdownButton<AppCurrency>(
                      value: _currency,
                      items: AppCurrency.values
                          .map(
                            (cur) => DropdownMenuItem(
                              value: cur,
                              child: Text(
                                '${cur.flag} ${cur.code}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => _currency = val);
                      },
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final p in presets)
                  ActionChip(
                    label: Text(AppFormatters.money(p, _currency)),
                    onPressed: () => _applyQuickAmount(p),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _noteCtrl,
              decoration: InputDecoration(
                labelText: 'Комментарий (необязательно)',
                hintText: _isWithdraw
                    ? 'Например, непредвиденный ремонт'
                    : 'Например, премия или часть зарплаты',
              ),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: _isWithdraw ? c.primary : c.warmAccent,
                foregroundColor: _isWithdraw
                    ? Theme.of(context).colorScheme.onPrimary
                    : c.onWarmAccent,
              ),
              onPressed: _submit,
              icon: Icon(
                _isWithdraw
                    ? Icons.check_rounded
                    : Icons.savings_rounded,
              ),
              label: Text(
                _isWithdraw ? 'Обновить сумму' : 'Отложить в цель',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Opens bottom sheet to add income with live auto-distribution preview.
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
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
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
  String? _error;

  @override
  void initState() {
    super.initState();
    _currency = widget.controller.activeCurrency;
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
      setState(() => _error = 'Введите сумму дохода');
      return;
    }

    await widget.controller.addIncomeWithAutoSplit(
      title: _titleCtrl.text,
      amount: amount,
      currency: _currency,
      applyAutoSplit: _applySplit,
    );
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.pocket;
    final s = widget.controller.settings;
    final parsed = AppFormatters.parseAmount(_amountCtrl.text) ?? 0;
    final split = FinanceCalculator.splitIncome(
      amount: parsed,
      mainGoalPct: s.splitMainGoalPct,
      emergencyPct: s.splitEmergencyPct,
      expensesPct: s.splitExpensesPct,
    );

    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        4,
        20,
        MediaQuery.viewInsetsOf(context).bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Добавить доход',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 4),
            Text(
              'Сумма автоматически распределится по вашим правилам.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _titleCtrl,
              decoration: const InputDecoration(
                labelText: 'Источник дохода',
                hintText: 'Зарплата, фриланс, бонус...',
              ),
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
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                    decoration: InputDecoration(
                      labelText: 'Сумма на руки',
                      hintText: '100 000',
                      errorText: _error,
                      suffixText: _currency.symbol,
                    ),
                    onChanged: (_) => setState(() => _error = null),
                  ),
                ),
                const SizedBox(width: 10),
                DropdownButtonHideUnderline(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: c.cardTint,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: c.border),
                    ),
                    child: DropdownButton<AppCurrency>(
                      value: _currency,
                      items: AppCurrency.values
                          .map(
                            (cur) => DropdownMenuItem(
                              value: cur,
                              child: Text(
                                '${cur.flag} ${cur.code}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => _currency = val);
                      },
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: _applySplit,
              onChanged: (val) => setState(() => _applySplit = val),
              title: const Text(
                'Автораспределение по целям',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              subtitle: Text(
                '${s.splitMainGoalPct}% цель • ${s.splitEmergencyPct}% резерв • ${s.splitExpensesPct}% расходы',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
            if (_applySplit) ...[
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: SizedBox(
                  height: 12,
                  child: Row(
                    children: [
                      if (split.mainGoalPct > 0)
                        Expanded(
                          flex: split.mainGoalPct,
                          child: Container(color: c.primary),
                        ),
                      if (split.emergencyPct > 0)
                        Expanded(
                          flex: split.emergencyPct,
                          child: Container(color: c.teal),
                        ),
                      if (split.expensesPct > 0)
                        Expanded(
                          flex: split.expensesPct,
                          child: Container(color: c.success),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: c.cardTint,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: c.border),
                ),
                child: Column(
                  children: [
                    _SplitPreviewRow(
                      color: c.primary,
                      label:
                          'Основная цель (${widget.controller.primaryGoal?.title ?? '—'}) • ${split.mainGoalPct}%',
                      value: AppFormatters.money(split.mainGoalAmount, _currency),
                    ),
                    const SizedBox(height: 8),
                    _SplitPreviewRow(
                      color: c.teal,
                      label: 'Резервный фонд • ${split.emergencyPct}%',
                      value:
                          AppFormatters.money(split.emergencyAmount, _currency),
                    ),
                    const SizedBox(height: 8),
                    _SplitPreviewRow(
                      color: c.success,
                      label: 'Текущие расходы • ${split.expensesPct}%',
                      value:
                          AppFormatters.money(split.expensesAmount, _currency),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _submit,
              icon: const Icon(Icons.auto_awesome_rounded),
              label: Text(
                _applySplit ? 'Зачислить и распределить' : 'Сохранить доход',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SplitPreviewRow extends StatelessWidget {
  const _SplitPreviewRow({
    required this.color,
    required this.label,
    required this.value,
  });

  final Color color;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            fontFeatures: [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}

/// Opens bottom sheet to create or edit a regular or one-time expense.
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
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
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
  late final TextEditingController _noteCtrl;
  late AppCurrency _currency;
  late ExpenseCategory _category;
  late bool _isRecurring;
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
    _noteCtrl = TextEditingController(text: e?.note ?? '');
    _currency = e?.currency ?? widget.controller.activeCurrency;
    _category = e?.category ?? ExpenseCategory.food;
    _isRecurring = e?.isRecurring ?? widget.defaultRecurring;
    _date = e?.date ?? DateTime.now();
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _amountCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final title = _titleCtrl.text.trim();
    final amount = AppFormatters.parseAmount(_amountCtrl.text);
    if (title.isEmpty) {
      setState(() => _error = 'Укажите название расхода');
      return;
    }
    if (amount == null || amount <= 0) {
      setState(() => _error = 'Введите сумму больше нуля');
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
      note: _noteCtrl.text.trim(),
    );
    await widget.controller.saveExpense(item);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.pocket;
    final isEditing = widget.existing != null;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        4,
        20,
        MediaQuery.viewInsetsOf(context).bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    isEditing ? 'Изменить расход' : 'Новый расход',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                ),
                if (isEditing)
                  IconButton(
                    tooltip: 'Удалить расход',
                    onPressed: () async {
                      await widget.controller.deleteExpense(widget.existing!.id);
                      if (context.mounted) Navigator.of(context).pop();
                    },
                    icon: Icon(Icons.delete_outline_rounded, color: c.danger),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(
                  value: true,
                  label: Text('Регулярный / мес.'),
                  icon: Icon(Icons.repeat_rounded),
                ),
                ButtonSegment(
                  value: false,
                  label: Text('Разовая трата'),
                  icon: Icon(Icons.event_note_rounded),
                ),
              ],
              selected: {_isRecurring},
              onSelectionChanged: (sel) =>
                  setState(() => _isRecurring = sel.first),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _titleCtrl,
              decoration: const InputDecoration(
                labelText: 'Название',
                hintText: 'Например, аренда, коммуналка, на посиделки',
              ),
              onChanged: (_) => setState(() => _error = null),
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
                      suffixText: _currency.symbol,
                      errorText: _error,
                    ),
                    onChanged: (_) => setState(() => _error = null),
                  ),
                ),
                const SizedBox(width: 10),
                DropdownButtonHideUnderline(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: c.cardTint,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: c.border),
                    ),
                    child: DropdownButton<AppCurrency>(
                      value: _currency,
                      items: AppCurrency.values
                          .map(
                            (cur) => DropdownMenuItem(
                              value: cur,
                              child: Text(
                                '${cur.flag} ${cur.code}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => _currency = val);
                      },
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              'Категория',
              style: Theme.of(context).textTheme.labelLarge,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final cat in ExpenseCategory.values)
                  ChoiceChip(
                    avatar: Icon(cat.icon, size: 18),
                    label: Text(cat.label),
                    selected: _category == cat,
                    onSelected: (_) => setState(() => _category = cat),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            OutlinedButton.icon(
              onPressed: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _date,
                  firstDate: DateTime(2020),
                  lastDate: DateTime(2035),
                  locale: const Locale('ru', 'RU'),
                );
                if (picked != null) setState(() => _date = picked);
              },
              icon: const Icon(Icons.calendar_today_rounded, size: 18),
              label: Text('Дата: ${AppFormatters.date(_date)}'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _noteCtrl,
              decoration: const InputDecoration(
                labelText: 'Заметка (необязательно)',
              ),
            ),
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: _submit,
              icon: const Icon(Icons.check_rounded),
              label: Text(isEditing ? 'Сохранить изменения' : 'Добавить расход'),
            ),
          ],
        ),
      ),
    );
  }
}
