import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/app_currency.dart';
import '../../../../domain/models/financial_goal.dart';
import '../../../core/app_controller.dart';
import '../../../core/app_theme.dart';
import '../../../core/formatters.dart';

/// Dead-simple goal creator/editor modal:
/// 1) Name (with 1-tap chips)  2) Amount  3) Term in months (live daily answer!)
/// Extra details (already saved, exact date/days, primary toggle) stay tucked away.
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
    builder: (_) => _SimpleGoalSheet(
      controller: controller,
      existing: existing,
    ),
  );
}

class _SimpleGoalSheet extends StatefulWidget {
  const _SimpleGoalSheet({required this.controller, this.existing});
  final AppController controller;
  final FinancialGoal? existing;

  @override
  State<_SimpleGoalSheet> createState() => _SimpleGoalSheetState();
}

class _SimpleGoalSheetState extends State<_SimpleGoalSheet> {
  late final TextEditingController _titleCtrl;
  late final TextEditingController _targetCtrl;
  late final TextEditingController _savedCtrl;
  late final TextEditingController _monthsCtrl;
  late AppCurrency _currency;
  late DateTime _deadline;
  late bool _isPrimary;
  bool _showMore = false;
  String? _error;

  static const _quickGoals = [
    ('Квартира', GoalIconKey.apartment),
    ('Машина', GoalIconKey.car),
    ('Телефон', GoalIconKey.laptop),
    ('Поездка', GoalIconKey.travel),
    ('Учёба', GoalIconKey.education),
  ];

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
      text: g == null ? '' : _numStr(g.targetAmount),
    );
    _savedCtrl = TextEditingController(
      text: g == null ? '0' : _numStr(g.savedAmount),
    );
    _currency = g?.currency ?? widget.controller.activeCurrency;
    _deadline =
        g?.deadline ?? DateTime(_today.year + 1, _today.month, _today.day);
    final days = math.max(1, _deadline.difference(_today).inDays);
    _monthsCtrl = TextEditingController(
      text: math.max(1, (days / 30.4375).round()).toString(),
    );
    _isPrimary = g?.isPrimary ?? widget.controller.regularGoals.isEmpty;
  }

  String _numStr(double val) =>
      val == val.roundToDouble() ? val.round().toString() : val.toString();

  @override
  void dispose() {
    _titleCtrl.dispose();
    _targetCtrl.dispose();
    _savedCtrl.dispose();
    _monthsCtrl.dispose();
    super.dispose();
  }

  void _setMonths(int m) {
    final safe = m.clamp(1, 240);
    setState(() {
      _monthsCtrl.text = safe.toString();
      _deadline = DateTime(_today.year, _today.month + safe, _today.day);
    });
  }

  Future<void> _submit() async {
    final title = _titleCtrl.text.trim();
    final target = AppFormatters.parseAmount(_targetCtrl.text);
    final saved = AppFormatters.parseAmount(_savedCtrl.text) ?? 0.0;

    if (title.isEmpty) {
      setState(() => _error = 'Напиши название цели');
      return;
    }
    if (target == null || target <= 0) {
      setState(() => _error = 'Укажи сумму больше нуля');
      return;
    }

    GoalIconKey icon = widget.existing?.iconKey ?? GoalIconKey.savings;
    for (final q in _quickGoals) {
      if (title.toLowerCase().contains(q.$1.toLowerCase())) {
        icon = q.$2;
        break;
      }
    }

    final existing = widget.existing;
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
      iconKey: icon,
      colorValue: existing?.colorValue ?? 0xFF0A6B4A,
    );
    await widget.controller.saveGoal(goal);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.pocket;
    final isEditing = widget.existing != null;
    final targetVal = AppFormatters.parseAmount(_targetCtrl.text) ?? 0;
    final savedVal = AppFormatters.parseAmount(_savedCtrl.text) ?? 0;
    final remain = math.max(0.0, targetVal - savedVal);
    final daysLeft = math.max(1, _deadline.difference(_today).inDays);
    final daily = remain / daysLeft;
    final monthly =
        daysLeft <= 30 ? remain : remain / (daysLeft / 30.4375);

    return Padding(
      padding: EdgeInsets.fromLTRB(
        18,
        2,
        18,
        MediaQuery.viewInsetsOf(context).bottom +
            MediaQuery.viewPaddingOf(context).bottom +
            20,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    isEditing ? 'Изменить цель' : 'Новая цель',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                ),
                if (isEditing && widget.existing?.isEmergencyFund != true)
                  IconButton(
                    tooltip: 'Удалить',
                    onPressed: () async {
                      await widget.controller.deleteGoal(widget.existing!.id);
                      if (context.mounted) Navigator.of(context).pop();
                    },
                    icon: Icon(Icons.delete_outline_rounded, color: c.danger),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            if (!isEditing) ...[
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  for (final item in _quickGoals)
                    ActionChip(
                      label: Text(item.$1),
                      onPressed: () =>
                          setState(() => _titleCtrl.text = item.$1),
                    ),
                ],
              ),
              const SizedBox(height: 12),
            ],
            TextField(
              controller: _titleCtrl,
              decoration: const InputDecoration(
                labelText: 'На что копишь?',
                hintText: 'Например, Телефон',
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
                      labelText: 'Сколько нужно',
                      hintText: '50 000',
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
                    ),
                    child: DropdownButton<AppCurrency>(
                      value: _currency,
                      items: AppCurrency.values
                          .map(
                            (cur) => DropdownMenuItem(
                              value: cur,
                              child: Text(
                                cur.code,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _currency = v);
                      },
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              'За сколько месяцев',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                for (final m in [3, 6, 12, 24, 36])
                  ChoiceChip(
                    label: Text('$m мес'),
                    selected: _monthsCtrl.text == m.toString(),
                    onSelected: (_) => _setMonths(m),
                  ),
              ],
            ),
            if (targetVal > 0) ...[
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: c.primaryContainer,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Откладывать нужно',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: c.primary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${AppFormatters.money(daily, _currency)} в день',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: c.textPrimary,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    Text(
                      'или ${AppFormatters.money(monthly, _currency)} в месяц · до ${AppFormatters.date(_deadline)}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 6),
            TextButton.icon(
              style: TextButton.styleFrom(alignment: Alignment.centerLeft),
              onPressed: () => setState(() => _showMore = !_showMore),
              icon: Icon(
                _showMore
                    ? Icons.keyboard_arrow_up_rounded
                    : Icons.keyboard_arrow_down_rounded,
              ),
              label: Text(
                _showMore
                    ? 'Скрыть доп. настройки'
                    : 'Уже есть деньги / выбрать дату',
              ),
            ),
            if (_showMore) ...[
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
              const SizedBox(height: 10),
              TextField(
                controller: _monthsCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Своё число месяцев',
                ),
                onChanged: (v) {
                  final parsed = int.tryParse(v);
                  if (parsed != null && parsed > 0) {
                    setState(() {
                      _deadline = DateTime(
                        _today.year,
                        _today.month + parsed.clamp(1, 240),
                        _today.day,
                      );
                    });
                  }
                },
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: _deadline,
                    firstDate: _today.add(const Duration(days: 1)),
                    lastDate: DateTime(_today.year + 30),
                    locale: const Locale('ru', 'RU'),
                  );
                  if (picked != null) {
                    final d = math.max(1, picked.difference(_today).inDays);
                    setState(() {
                      _deadline = picked;
                      _monthsCtrl.text =
                          math.max(1, (d / 30.4375).round()).toString();
                    });
                  }
                },
                icon: const Icon(Icons.calendar_today_rounded, size: 17),
                label: Text('Дата: ${AppFormatters.date(_deadline)}'),
              ),
              if (widget.existing?.isEmergencyFund != true)
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _isPrimary,
                  onChanged: (v) => setState(() => _isPrimary = v),
                  title: const Text('Сделать главной целью'),
                ),
            ],
            const SizedBox(height: 14),
            FilledButton(
              style: FilledButton.styleFrom(
                minimumSize: const Size(double.infinity, 54),
              ),
              onPressed: _submit,
              child: Text(isEditing ? 'Сохранить' : 'Готово'),
            ),
          ],
        ),
      ),
    );
  }
}
