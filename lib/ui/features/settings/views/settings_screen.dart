import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/app_currency.dart';
import '../../../../domain/models/tax_regime.dart';
import '../../../core/app_controller.dart';
import '../../../core/app_theme.dart';
import '../../../core/formatters.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, required this.controller});

  final AppController controller;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late int _mainPct;
  late int _emergencyPct;
  late int _expensesPct;

  @override
  void initState() {
    super.initState();
    _syncFromController();
  }

  void _syncFromController() {
    final s = widget.controller.settings;
    _mainPct = s.splitMainGoalPct;
    _emergencyPct = s.splitEmergencyPct;
    _expensesPct = s.splitExpensesPct;
  }

  void _setPreset(int main, int emergency, int expenses) {
    setState(() {
      _mainPct = main;
      _emergencyPct = emergency;
      _expensesPct = expenses;
    });
    widget.controller.setAutoSplit(
      mainGoalPct: main,
      emergencyPct: emergency,
      expensesPct: expenses,
    );
  }

  void _updateMain(int nextMain) {
    final remaining = 100 - nextMain;
    final currentOther = _emergencyPct + _expensesPct;
    final nextEm = currentOther > 0
        ? (remaining * _emergencyPct / currentOther).round()
        : (remaining / 2).round();
    final nextExp = remaining - nextEm;
    setState(() {
      _mainPct = nextMain;
      _emergencyPct = nextEm.clamp(0, remaining);
      _expensesPct = nextExp.clamp(0, remaining);
    });
  }

  void _updateEmergency(int nextEm) {
    final maxEm = 100 - _mainPct;
    final clamped = nextEm.clamp(0, maxEm);
    setState(() {
      _emergencyPct = clamped;
      _expensesPct = 100 - _mainPct - clamped;
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.pocket;
    final controller = widget.controller;
    final s = controller.settings;
    final rates = controller.rates;
    final primary = s.primaryCurrency;

    final rateDisplayItems = [
      for (final cur in AppCurrency.values)
        if (cur != primary)
          (
            currency: cur,
            unit: cur == AppCurrency.uzs
                ? 10000.0
                : cur == AppCurrency.krw
                    ? 1000.0
                    : cur == AppCurrency.kzt
                        ? 100.0
                        : 1.0,
          ),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Настройки')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          // 1. Primary Currency Selection
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.currency_exchange_rounded,
                          color: c.primary, size: 22),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Основная валюта',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Все цели и расчёты по умолчанию открываются в выбранной валюте.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final cur in AppCurrency.values)
                        ChoiceChip(
                          label: Text('${cur.flag} ${cur.code} (${cur.symbol})'),
                          selected: s.primaryCurrency == cur,
                          onSelected: (_) =>
                              controller.setPrimaryCurrency(cur),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // 2. Live Exchange Rates Table
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Курсы валют',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            Text(
                              '${rates.source} • ${AppFormatters.dateTime(rates.updatedAt)}',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      FilledButton.tonalIcon(
                        onPressed: controller.isRefreshingRates
                            ? null
                            : () =>
                                controller.refreshRates(userInitiated: true),
                        icon: controller.isRefreshingRates
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child:
                                    CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Icon(Icons.refresh_rounded, size: 18),
                        label: const Text('Обновить'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  for (int i = 0; i < rateDisplayItems.length; i++) ...[
                    Builder(
                      builder: (_) {
                        final item = rateDisplayItems[i];
                        final converted = rates.convert(
                          item.unit,
                          from: item.currency,
                          to: primary,
                        );
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Row(
                            children: [
                              Text(
                                item.currency.flag,
                                style: const TextStyle(fontSize: 20),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  '${item.unit.round()} ${item.currency.code} (${item.currency.shortNameRu})',
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              Text(
                                '${AppFormatters.rate(converted)} ${primary.symbol}',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  color: c.primary,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                    if (i < rateDisplayItems.length - 1)
                      Divider(height: 1, color: c.border),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // 3. Auto-distribution rules (50 / 20 / 30 customizable)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.pie_chart_rounded, color: c.teal, size: 22),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Автораспределение дохода',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Когда добавляете доход, сумма автоматически делится между целью, резервом и текущими расходами.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ActionChip(
                        label: const Text('Баланс 50/20/30'),
                        onPressed: () => _setPreset(50, 20, 30),
                      ),
                      ActionChip(
                        label: const Text('Цель 60/20/20'),
                        onPressed: () => _setPreset(60, 20, 20),
                      ),
                      ActionChip(
                        label: const Text('Защита 35/35/30'),
                        onPressed: () => _setPreset(35, 35, 30),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: SizedBox(
                      height: 12,
                      child: Row(
                        children: [
                          if (_mainPct > 0)
                            Expanded(
                              flex: _mainPct,
                              child: Container(color: c.primary),
                            ),
                          if (_emergencyPct > 0)
                            Expanded(
                              flex: _emergencyPct,
                              child: Container(color: c.teal),
                            ),
                          if (_expensesPct > 0)
                            Expanded(
                              flex: _expensesPct,
                              child: Container(color: c.success),
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _SplitSliderRow(
                    label: 'Основная цель',
                    percent: _mainPct,
                    color: c.primary,
                    max: 100,
                    onChanged: (v) => _updateMain(v.round()),
                  ),
                  _SplitSliderRow(
                    label: 'Резервный фонд',
                    percent: _emergencyPct,
                    color: c.teal,
                    max: (100 - _mainPct).toDouble(),
                    onChanged: (v) => _updateEmergency(v.round()),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      children: [
                        Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: c.success,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Expanded(
                          child: Text(
                            'Текущие расходы (остаток)',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Text(
                          '$_expensesPct%',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: c.success,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () => controller.setAutoSplit(
                        mainGoalPct: _mainPct,
                        emergencyPct: _emergencyPct,
                        expensesPct: _expensesPct,
                      ),
                      child: const Text('Сохранить распределение'),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // 4. Default Tax Regime
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Налог по умолчанию',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  RadioGroup<TaxRegime>(
                    groupValue: s.taxRegime,
                    onChanged: (val) {
                      if (val != null) controller.setTaxRegime(val);
                    },
                    child: Column(
                      children: [
                        for (final regime in TaxRegime.values)
                          RadioListTile<TaxRegime>(
                            contentPadding: EdgeInsets.zero,
                            value: regime,
                            title: Text(
                              regime == TaxRegime.custom
                                  ? '${regime.label} (${(s.customTaxRate * 100).round()}%)'
                                  : regime.label,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              regime.description,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // 5. Theme & Reminders
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Оформление и напоминания',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  SegmentedButton<ThemeMode>(
                    showSelectedIcon: false,
                    segments: const [
                      ButtonSegment(
                        value: ThemeMode.system,
                        label: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text('Авто'),
                        ),
                        icon: Icon(Icons.brightness_auto_rounded, size: 18),
                      ),
                      ButtonSegment(
                        value: ThemeMode.light,
                        label: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text('Свет'),
                        ),
                        icon: Icon(Icons.light_mode_rounded, size: 18),
                      ),
                      ButtonSegment(
                        value: ThemeMode.dark,
                        label: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text('Тьма'),
                        ),
                        icon: Icon(Icons.dark_mode_rounded, size: 18),
                      ),
                    ],
                    selected: {s.themeMode},
                    onSelectionChanged: (sel) =>
                        controller.setThemeMode(sel.first),
                  ),
                  const SizedBox(height: 14),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    value: s.remindersEnabled,
                    onChanged: (enabled) =>
                        controller.setReminders(enabled: enabled),
                    title: const Text(
                      'Ежедневное напоминание',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(
                      'Мягкий пинг в ${AppFormatters.time(s.reminderHour, s.reminderMinute)}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                  if (s.remindersEnabled)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          final picked = await showTimePicker(
                            context: context,
                            initialTime: TimeOfDay(
                              hour: s.reminderHour,
                              minute: s.reminderMinute,
                            ),
                          );
                          if (picked != null) {
                            await controller.setReminders(
                              enabled: true,
                              hour: picked.hour,
                              minute: picked.minute,
                            );
                          }
                        },
                        icon: const Icon(Icons.schedule_rounded),
                        label: Text(
                          'Время: ${AppFormatters.time(s.reminderHour, s.reminderMinute)}',
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // 6. Local Data & Privacy
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.lock_outline_rounded,
                          color: c.success, size: 22),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Приватность и данные',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Все цели, расходы и история хранятся локально на вашем устройстве в базе SQLite.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            await controller.restoreDemoData();
                            _syncFromController();
                          },
                          icon: const Icon(Icons.restore_rounded),
                          label: const Text('Демо-пример'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: c.danger,
                            side: BorderSide(color: c.danger.withValues(alpha: 0.4)),
                          ),
                          onPressed: () => _confirmReset(context, controller),
                          icon: const Icon(Icons.delete_sweep_rounded),
                          label: const Text('Очистить'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Center(
            child: Text(
              'PocketSpeed v1.0.0 • Спокойные финансы',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmReset(
    BuildContext context,
    AppController controller,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('Начать с чистого листа?'),
        content: const Text(
          'Все созданные цели, расходы и история операций будут удалены с устройства. Курсы валют и настройки останутся.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(false),
            child: const Text('Отмена'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: context.pocket.danger,
            ),
            onPressed: () => Navigator.of(dialogCtx).pop(true),
            child: const Text('Очистить'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await controller.clearAllData();
    }
  }
}

class _SplitSliderRow extends StatelessWidget {
  const _SplitSliderRow({
    required this.label,
    required this.percent,
    required this.color,
    required this.max,
    required this.onChanged,
  });

  final String label;
  final int percent;
  final Color color;
  final double max;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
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
                style:
                    const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
              ),
            ),
            Text(
              '$percent%',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
          ],
        ),
        Slider(
          value: percent.toDouble().clamp(0, max),
          min: 0,
          max: max <= 0 ? 1 : max,
          activeColor: color,
          onChanged: max <= 0 ? null : onChanged,
        ),
      ],
    );
  }
}
