import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/app_currency.dart';
import '../../../../domain/models/financial_goal.dart';
import '../../../core/app_controller.dart';
import '../../../core/app_theme.dart';
import '../../../core/formatters.dart';

/// Clean bottom sheet to configure «Заначка» (подушка безопасности):
/// lets the user enter ANY custom target amount or auto 3–6 months of living expenses,
/// edit how much is already saved, choose currency, and control monthly plan duration.
Future<void> showEmergencyEditorSheet(
  BuildContext context, {
  required AppController controller,
  required FinancialGoal emergencyGoal,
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
    builder: (_) => _EmergencyEditorSheet(
      controller: controller,
      emergencyGoal: emergencyGoal,
    ),
  );
}

class _EmergencyEditorSheet extends StatefulWidget {
  const _EmergencyEditorSheet({
    required this.controller,
    required this.emergencyGoal,
  });

  final AppController controller;
  final FinancialGoal emergencyGoal;

  @override
  State<_EmergencyEditorSheet> createState() => _EmergencyEditorSheetState();
}

class _EmergencyEditorSheetState extends State<_EmergencyEditorSheet> {
  late bool _useCustom;
  late AppCurrency _currency;
  late int _targetMonths;
  late int _planMonths;
  late bool _includeInPlan;
  late final TextEditingController _targetCtrl;
  late final TextEditingController _savedCtrl;
  String? _error;

  @override
  void initState() {
    super.initState();
    final s = widget.controller.settings;
    final g = widget.emergencyGoal;
    _useCustom = s.emergencyUseCustomTarget;
    _currency = g.currency;
    _targetMonths = s.emergencyMonthsTarget.clamp(3, 6);
    _planMonths = s.emergencyPlanMonths.clamp(1, 60);
    _includeInPlan = s.includeEmergencyInPlan;
    _targetCtrl = TextEditingController(text: _formatInput(g.targetAmount));
    _savedCtrl = TextEditingController(text: _formatInput(g.savedAmount));
  }

  String _formatInput(double val) =>
      val == val.roundToDouble() ? val.round().toString() : val.toString();

  @override
  void dispose() {
    _targetCtrl.dispose();
    _savedCtrl.dispose();
    super.dispose();
  }

  double _recurringInSelectedCurrency() {
    double total = 0;
    for (final exp in widget.controller.recurringExpenses) {
      total += widget.controller.convertCurrency(
        exp.amount,
        from: exp.currency,
        to: _currency,
      );
    }
    return total;
  }

  List<double> _quickTargets(AppCurrency cur) {
    return switch (cur) {
      AppCurrency.usd || AppCurrency.cny => [1000, 3000, 5000, 10000],
      AppCurrency.tjs => [5000, 10000, 20000, 50000],
      AppCurrency.uzs || AppCurrency.krw => [5000000, 10000000, 25000000, 50000000],
      AppCurrency.kzt => [300000, 500000, 1000000, 2000000],
      AppCurrency.rub => [100000, 200000, 300000, 500000, 1000000],
    };
  }

  void _onCurrencyChanged(AppCurrency next) {
    if (next == _currency) return;
    final oldTarget = AppFormatters.parseAmount(_targetCtrl.text) ?? 0;
    final oldSaved = AppFormatters.parseAmount(_savedCtrl.text) ?? 0;
    setState(() {
      if (oldTarget > 0) {
        final convTarget = widget.controller.convertCurrency(
          oldTarget,
          from: _currency,
          to: next,
        );
        _targetCtrl.text = convTarget.round().toString();
      }
      if (oldSaved > 0) {
        final convSaved = widget.controller.convertCurrency(
          oldSaved,
          from: _currency,
          to: next,
        );
        _savedCtrl.text = convSaved.round().toString();
      }
      _currency = next;
    });
  }

  Future<void> _submit() async {
    final saved = AppFormatters.parseAmount(_savedCtrl.text) ?? 0.0;
    double? customTarget;
    if (_useCustom) {
      customTarget = AppFormatters.parseAmount(_targetCtrl.text);
      if (customTarget == null || customTarget <= 0) {
        setState(() => _error = 'Введи нужную сумму подушки больше нуля');
        return;
      }
    }

    await widget.controller.updateEmergencyGoal(
      useCustomTarget: _useCustom,
      customTargetAmount: customTarget,
      savedAmount: saved,
      currency: _currency,
      targetMonths: _targetMonths,
      planMonths: _planMonths,
      includeInPlan: _includeInPlan,
    );
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.pocket;
    final recurring = _recurringInSelectedCurrency();
    final autoTarget =
        recurring > 0 ? recurring * _targetMonths : widget.emergencyGoal.targetAmount;
    final effectiveTarget = _useCustom
        ? (AppFormatters.parseAmount(_targetCtrl.text) ?? 0)
        : autoTarget;
    final savedVal = AppFormatters.parseAmount(_savedCtrl.text) ?? 0;
    final remaining = math.max(0.0, effectiveTarget - savedVal);
    final perMonth = _planMonths > 0 ? remaining / _planMonths : 0.0;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Flexible(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(18, 2, 18, 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: c.goldContainer,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.shield_rounded, size: 18, color: c.gold),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Настроить заначку',
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Укажи любую свою сумму или оставь расчёт от трат на жизнь.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 12),

                // Mode toggle: Custom vs Auto
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    ChoiceChip(
                      selectedColor: c.goldContainer,
                      label: Text(
                        'Своя сумма',
                        style: TextStyle(
                          color: _useCustom ? c.gold : c.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      selected: _useCustom,
                      onSelected: (_) => setState(() {
                        _useCustom = true;
                        _error = null;
                      }),
                    ),
                    ChoiceChip(
                      selectedColor: c.goldContainer,
                      label: Text(
                        'Авто (3–6 мес)',
                        style: TextStyle(
                          color: !_useCustom ? c.gold : c.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      selected: !_useCustom,
                      onSelected: (_) => setState(() {
                        _useCustom = false;
                        _error = null;
                      }),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                if (_useCustom) ...[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _targetCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                          decoration: InputDecoration(
                            labelText: 'Нужная сумма подушки',
                            hintText: '300 000',
                            suffixText: _currency.symbol,
                            errorText: _error,
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide:
                                  BorderSide(color: c.goldBar, width: 1.8),
                            ),
                          ),
                          onChanged: (_) => setState(() => _error = null),
                        ),
                      ),
                      const SizedBox(width: 8),
                      DropdownButtonHideUnderline(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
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
                              if (v != null) _onCurrencyChanged(v);
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final val in _quickTargets(_currency))
                        ActionChip(
                          label: Text(AppFormatters.moneyCompact(val, _currency)),
                          onPressed: () {
                            setState(() {
                              _targetCtrl.text = val.round().toString();
                              _error = null;
                            });
                          },
                        ),
                    ],
                  ),
                ] else ...[
                  Text(
                    recurring > 0
                        ? 'Траты на жизнь: ${AppFormatters.money(recurring, _currency)}/мес'
                        : 'Постоянные траты ещё не добавлены — укажи их в «Тратах» или выбери «Своя сумма».',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final m in [3, 4, 5, 6])
                        ChoiceChip(
                          selectedColor: c.goldContainer,
                          label: Text(
                            '$m мес',
                            style: TextStyle(
                              color: _targetMonths == m ? c.gold : c.textPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          selected: _targetMonths == m,
                          onSelected: (_) => setState(() => _targetMonths = m),
                        ),
                    ],
                  ),
                ],

                const SizedBox(height: 12),
                TextField(
                  controller: _savedCtrl,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: 'Уже лежит в подушке',
                    hintText: '0',
                    suffixText: _currency.symbol,
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(color: c.goldBar, width: 1.8),
                    ),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 12),
                Text(
                  'За сколько месяцев собрать',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final m in [6, 12, 18, 24])
                      ChoiceChip(
                        selectedColor: c.goldContainer,
                        label: Text(
                          '$m мес',
                          style: TextStyle(
                            color: _planMonths == m ? c.gold : c.textPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        selected: _planMonths == m,
                        onSelected: (_) => setState(() => _planMonths = m),
                      ),
                  ],
                ),
                if (effectiveTarget > 0) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: c.goldContainer,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          remaining > 0
                              ? 'В месяц в подушку'
                              : 'Подушка уже собрана!',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: c.gold,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          remaining > 0
                              ? '${AppFormatters.money(perMonth, _currency)}/мес · цель ${AppFormatters.moneyCompact(effectiveTarget, _currency)}'
                              : AppFormatters.money(savedVal, _currency),
                          style: TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w800,
                            color: c.textPrimary,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 6),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _includeInPlan,
                  activeTrackColor: c.goldBar,
                  onChanged: (v) => setState(() => _includeInPlan = v),
                  title: const Text(
                    'Считать вместе с доходом',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    'Добавит эту сумму к дневному плану на главной.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
                TextButton(
                  onPressed: () async {
                    await widget.controller.removeEmergencyFund();
                    if (context.mounted) Navigator.of(context).pop();
                  },
                  child: Text(
                    'Убрать заначку',
                    style: TextStyle(
                      color: c.danger,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(
            18,
            8,
            18,
            sheetBottomPadding(context, min: 16),
          ),
          child: FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: c.goldBar,
              foregroundColor: c.onGold,
              minimumSize: const Size(double.infinity, 50),
            ),
            onPressed: _submit,
            child: const Text('Сохранить'),
          ),
        ),
      ],
    );
  }
}
