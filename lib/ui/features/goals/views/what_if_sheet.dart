import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/financial_goal.dart';
import '../../../core/app_controller.dart';
import '../../../core/app_theme.dart';
import '../../../core/formatters.dart';

/// Interactive «Что если?» (Goal Accelerator) modal sheet:
/// move a slider to see how changing daily savings shifts the goal completion date,
/// and apply the new deadline in one tap.
Future<void> showWhatIfGoalSheet(
  BuildContext context, {
  required AppController controller,
  required FinancialGoal goal,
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
    builder: (_) => _WhatIfGoalSheet(controller: controller, goal: goal),
  );
}

class _WhatIfGoalSheet extends StatefulWidget {
  const _WhatIfGoalSheet({required this.controller, required this.goal});
  final AppController controller;
  final FinancialGoal goal;

  @override
  State<_WhatIfGoalSheet> createState() => _WhatIfGoalSheetState();
}

class _WhatIfGoalSheetState extends State<_WhatIfGoalSheet> {
  late double _multiplier;

  @override
  void initState() {
    super.initState();
    _multiplier = 1.25;
  }

  DateTime get _today {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.pocket;
    final goal = widget.goal;
    final cur = widget.controller.activeCurrency;
    final remaining = widget.controller.convertToActive(
      goal.remainingAmount,
      goal.currency,
    );
    final currentDays = math.max(1, goal.daysLeft(from: _today));
    final currentDaily = remaining / currentDays;
    final currentMonthly = currentDaily * 30.4375;

    final simDaily = math.max(1.0, currentDaily * _multiplier);
    final simMonthly = simDaily * 30.4375;
    final simDays = remaining <= 0 ? 0 : (remaining / simDaily).ceil();
    final deltaDays = currentDays - simDays; // >0 means earlier!
    final simDate = _today.add(Duration(days: simDays));
    final isFaster = deltaDays > 0;
    final isSlower = deltaDays < 0;

    final accent = isFaster ? c.primary : (isSlower ? c.warmAccent : c.gold);
    final accentBg =
        isFaster ? c.primaryContainer : (isSlower ? c.warmContainer : c.goldContainer);

    if (remaining <= 0) {
      return SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(18, 2, 18, sheetBottomPadding(context)),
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
                  child: Icon(Icons.auto_awesome_rounded, size: 18, color: c.gold),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Что если? · ${goal.title}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: c.primaryContainer,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Text(
                'Эта цель уже достигнута! Поздравляем.',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: c.primary,
                ),
              ),
            ),
          ],
        ),
      );
    }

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
                      child: Icon(
                        Icons.auto_awesome_rounded,
                        size: 18,
                        color: c.gold,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Что если? · ${goal.title}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Подвигай ползунок — сразу видно, когда доберёшься до цели.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 14),

                // Live Result Card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: accentBg,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isFaster
                            ? 'На ${AppFormatters.daysRu(deltaDays)} раньше!'
                            : isSlower
                                ? 'На ${AppFormatters.daysRu(-deltaDays)} позже'
                                : 'Как по текущему плану',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: accent,
                        ),
                      ),
                      const SizedBox(height: 4),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Готово ${AppFormatters.date(simDate)}',
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Через ${AppFormatters.daysRu(simDays)} вместо ${AppFormatters.daysRu(currentDays)}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Если откладывать в день',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          Text(
                            AppFormatters.money(simDaily, cur),
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: c.textPrimary,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          'В месяц',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        Text(
                          AppFormatters.moneyCompact(simMonthly, cur),
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: c.textSecondary,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    activeTrackColor: accent,
                    thumbColor: accent,
                    inactiveTrackColor: c.cardTint,
                  ),
                  child: Slider(
                    value: _multiplier.clamp(0.5, 2.5),
                    min: 0.5,
                    max: 2.5,
                    divisions: 40,
                    onChanged: (v) => setState(() => _multiplier = v),
                  ),
                ),
                Text(
                  'Сейчас: ${AppFormatters.money(currentDaily, cur)}/день (${AppFormatters.moneyCompact(currentMonthly, cur)}/мес)',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 10),

                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final preset in [
                      (0.8, 'Спокойнее (−20%)'),
                      (1.2, '+20%'),
                      (1.5, '+50%'),
                      (2.0, 'В 2 раза быстрее'),
                    ])
                      ChoiceChip(
                        selectedColor: c.goldContainer,
                        label: Text(
                          preset.$2,
                          style: TextStyle(
                            fontSize: 12.5,
                            color: (_multiplier - preset.$1).abs() < 0.03
                                ? c.gold
                                : c.textPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        selected: (_multiplier - preset.$1).abs() < 0.03,
                        onSelected: (_) =>
                            setState(() => _multiplier = preset.$1),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(
            18,
            10,
            18,
            sheetBottomPadding(context, min: 16),
          ),
          child: FilledButton(
            onPressed: deltaDays == 0
                ? () => Navigator.of(context).pop()
                : () async {
                    await widget.controller.saveGoal(
                      goal.copyWith(deadline: simDate),
                    );
                    if (context.mounted) Navigator.of(context).pop();
                  },
            child: Text(
              deltaDays == 0
                  ? 'Оставить как есть'
                  : 'Применить дату ${AppFormatters.dayMonth(simDate)}',
            ),
          ),
        ),
      ],
    );
  }
}
