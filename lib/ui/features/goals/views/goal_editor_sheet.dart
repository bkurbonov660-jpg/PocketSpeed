import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/app_currency.dart';
import '../../../../domain/models/financial_goal.dart';
import '../../../core/app_controller.dart';
import '../../../core/app_theme.dart';
import '../../../core/formatters.dart';

enum _DeadlineMode { months, days, date }

/// Modal bottom sheet to create or edit a financial goal with synced date/months/days.
Future<void> showGoalEditorSheet(
  BuildContext context, {
  required AppController controller,
  FinancialGoal? existing,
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
    builder: (_) => _GoalEditorSheet(
      controller: controller,
      existing: existing,
    ),
  );
}

class _GoalEditorSheet extends StatefulWidget {
  const _GoalEditorSheet({required this.controller, this.existing});

  final AppController controller;
  final FinancialGoal? existing;

  @override
  State<_GoalEditorSheet> createState() => _GoalEditorSheetState();
}

class _GoalEditorSheetState extends State<_GoalEditorSheet> {
  late final TextEditingController _titleCtrl;
  late final TextEditingController _targetCtrl;
  late final TextEditingController _savedCtrl;
  late final TextEditingController _monthsCtrl;
  late final TextEditingController _daysCtrl;
  late final TextEditingController _noteCtrl;

  late AppCurrency _currency;
  late DateTime _deadline;
  late GoalIconKey _iconKey;
  late bool _isPrimary;
  _DeadlineMode _mode = _DeadlineMode.months;
  String? _error;

  DateTime get _today {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  @override
  void initState() {
    super.initState();
    final g = widget.existing;
    _titleCtrl = TextEditingController(text: g?.title ?? '');
    _targetCtrl = TextEditingController(
      text: g == null ? '' : _numText(g.targetAmount),
    );
    _savedCtrl = TextEditingController(
      text: g == null ? '0' : _numText(g.savedAmount),
    );
    _currency = g?.currency ?? widget.controller.activeCurrency;
    _deadline = g?.deadline ?? DateTime(_today.year + 1, _today.month, _today.day);
    final days = math.max(1, _deadline.difference(_today).inDays);
    _daysCtrl = TextEditingController(text: days.toString());
    _monthsCtrl = TextEditingController(
      text: math.max(1, (days / 30.4375).round()).toString(),
    );
    _noteCtrl = TextEditingController(text: g?.note ?? '');
    _iconKey = g?.iconKey ?? GoalIconKey.apartment;
    _isPrimary = g?.isPrimary ?? widget.controller.regularGoals.isEmpty;
  }

  String _numText(double value) {
    if (value == value.roundToDouble()) return value.round().toString();
    return value.toStringAsFixed(2);
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _targetCtrl.dispose();
    _savedCtrl.dispose();
    _monthsCtrl.dispose();
    _daysCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  void _syncFromMonths(int months) {
    final safe = months.clamp(1, 360);
    final nextDate = DateTime(_today.year, _today.month + safe, _today.day);
    final nextDays = math.max(1, nextDate.difference(_today).inDays);
    setState(() {
      _deadline = nextDate;
      _daysCtrl.text = nextDays.toString();
    });
  }

  void _syncFromDays(int days) {
    final safe = days.clamp(1, 10000);
    final nextDate = _today.add(Duration(days: safe));
    final nextMonths = math.max(1, (safe / 30.4375).round());
    setState(() {
      _deadline = nextDate;
      _monthsCtrl.text = nextMonths.toString();
    });
  }

  void _syncFromDate(DateTime date) {
    final normalized = DateTime(date.year, date.month, date.day);
    final days = math.max(1, normalized.difference(_today).inDays);
    final months = math.max(1, (days / 30.4375).round());
    setState(() {
      _deadline = normalized;
      _daysCtrl.text = days.toString();
      _monthsCtrl.text = months.toString();
    });
  }

  Future<void> _submit() async {
    final title = _titleCtrl.text.trim();
    final target = AppFormatters.parseAmount(_targetCtrl.text);
    final saved = AppFormatters.parseAmount(_savedCtrl.text) ?? 0.0;

    if (title.isEmpty) {
      setState(() => _error = 'Введите название цели');
      return;
    }
    if (target == null || target <= 0) {
      setState(() => _error = 'Введите целевую сумму больше нуля');
      return;
    }

    final existing = widget.existing;
    final palette = [
      0xFF0B5A87,
      0xFF087570,
      0xFF107550,
      0xFF286996,
      0xFF1D7A8A,
    ];
    final colorValue = existing?.colorValue ??
        palette[widget.controller.goals.length % palette.length];

    final goal = FinancialGoal(
      id: existing?.id ?? 'goal_${DateTime.now().microsecondsSinceEpoch}',
      title: title,
      targetAmount: target,
      savedAmount: saved,
      currency: _currency,
      deadline: _deadline,
      createdAt: existing?.createdAt ?? DateTime.now(),
      isPrimary: existing?.isEmergencyFund == true ? false : _isPrimary,
      isEmergencyFund: existing?.isEmergencyFund ?? false,
      iconKey: _iconKey,
      colorValue: colorValue,
      note: _noteCtrl.text.trim(),
    );

    await widget.controller.saveGoal(goal);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.pocket;
    final isEditing = widget.existing != null;
    final isEmergency = widget.existing?.isEmergencyFund ?? false;

    final targetVal = AppFormatters.parseAmount(_targetCtrl.text) ?? 0;
    final savedVal = AppFormatters.parseAmount(_savedCtrl.text) ?? 0;
    final remaining = math.max(0.0, targetVal - savedVal);
    final daysLeft = math.max(1, _deadline.difference(_today).inDays);
    final dailyNeed = remaining / daysLeft;
    final weeklyNeed = daysLeft < 7 ? remaining : dailyNeed * 7;
    final monthlyNeed =
        daysLeft <= 30 ? remaining : remaining / (daysLeft / 30.4375);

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
                    isEditing ? 'Настроить цель' : 'Новая финансовая цель',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                ),
                if (isEditing && !isEmergency)
                  IconButton(
                    tooltip: 'Удалить цель',
                    onPressed: () async {
                      await widget.controller.deleteGoal(widget.existing!.id);
                      if (context.mounted) Navigator.of(context).pop();
                    },
                    icon: Icon(Icons.delete_outline_rounded, color: c.danger),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _titleCtrl,
              decoration: const InputDecoration(
                labelText: 'Название цели',
                hintText: 'Например, На квартиру или Отпуск',
              ),
              onChanged: (_) => setState(() => _error = null),
            ),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextField(
                    controller: _targetCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                    decoration: InputDecoration(
                      labelText: 'Сумма цели',
                      hintText: '2 000 000',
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
            const SizedBox(height: 12),
            TextField(
              controller: _savedCtrl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: 'Уже накоплено',
                suffixText: _currency.symbol,
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 16),
            Text(
              'Срок достижения',
              style: Theme.of(context).textTheme.labelLarge,
            ),
            const SizedBox(height: 8),
            SegmentedButton<_DeadlineMode>(
              segments: const [
                ButtonSegment(
                  value: _DeadlineMode.months,
                  label: Text('Месяцы'),
                ),
                ButtonSegment(
                  value: _DeadlineMode.days,
                  label: Text('Дни'),
                ),
                ButtonSegment(
                  value: _DeadlineMode.date,
                  label: Text('Дата'),
                ),
              ],
              selected: {_mode},
              onSelectionChanged: (sel) => setState(() => _mode = sel.first),
            ),
            const SizedBox(height: 10),
            if (_mode == _DeadlineMode.months) ...[
              TextField(
                controller: _monthsCtrl,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Количество месяцев',
                  helperText: 'Дата цели: ${AppFormatters.date(_deadline)}',
                ),
                onChanged: (val) {
                  final parsed = int.tryParse(val);
                  if (parsed != null && parsed > 0) _syncFromMonths(parsed);
                },
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final m in [3, 6, 12, 18, 24, 36])
                    ActionChip(
                      label: Text('$m мес.'),
                      onPressed: () {
                        _monthsCtrl.text = m.toString();
                        _syncFromMonths(m);
                      },
                    ),
                ],
              ),
            ] else if (_mode == _DeadlineMode.days) ...[
              TextField(
                controller: _daysCtrl,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Количество дней',
                  helperText: 'Дата цели: ${AppFormatters.date(_deadline)}',
                ),
                onChanged: (val) {
                  final parsed = int.tryParse(val);
                  if (parsed != null && parsed > 0) _syncFromDays(parsed);
                },
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final d in [30, 90, 180, 365, 730])
                    ActionChip(
                      label: Text('$d дн.'),
                      onPressed: () {
                        _daysCtrl.text = d.toString();
                        _syncFromDays(d);
                      },
                    ),
                ],
              ),
            ] else ...[
              OutlinedButton.icon(
                onPressed: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: _deadline,
                    firstDate: _today.add(const Duration(days: 1)),
                    lastDate: DateTime(_today.year + 30),
                    locale: const Locale('ru', 'RU'),
                  );
                  if (picked != null) _syncFromDate(picked);
                },
                icon: const Icon(Icons.calendar_month_rounded),
                label: Text(
                  'Выбрать дату: ${AppFormatters.date(_deadline)} (${AppFormatters.daysRu(daysLeft)})',
                ),
              ),
            ],
            const SizedBox(height: 14),
            if (targetVal > 0)
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: c.primaryContainer,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: c.primary.withValues(alpha: 0.25)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Нужно откладывать чистыми',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: c.primary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(
                          child: _PreviewMetric(
                            label: 'В месяц',
                            value: AppFormatters.money(monthlyNeed, _currency),
                          ),
                        ),
                        Expanded(
                          child: _PreviewMetric(
                            label: 'В неделю',
                            value: AppFormatters.money(weeklyNeed, _currency),
                          ),
                        ),
                        Expanded(
                          child: _PreviewMetric(
                            label: 'В день',
                            value: AppFormatters.money(dailyNeed, _currency),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 14),
            Text('Иконка', style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final key in GoalIconKey.values)
                  ChoiceChip(
                    avatar: Icon(key.icon, size: 18),
                    label: Text(key.label),
                    selected: _iconKey == key,
                    onSelected: (_) => setState(() => _iconKey = key),
                  ),
              ],
            ),
            if (!isEmergency) ...[
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: _isPrimary,
                onChanged: (val) => setState(() => _isPrimary = val),
                title: const Text(
                  'Сделать основной целью',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                subtitle: const Text('Показывается на главном экране'),
              ),
            ],
            const SizedBox(height: 8),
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
              label: Text(isEditing ? 'Сохранить цель' : 'Создать цель'),
            ),
          ],
        ),
      ),
    );
  }
}

class _PreviewMetric extends StatelessWidget {
  const _PreviewMetric({required this.label, required this.value});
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
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ],
    );
  }
}
