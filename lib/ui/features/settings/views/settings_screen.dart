import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/app_currency.dart';
import '../../../../domain/models/tax_regime.dart';
import '../../../core/app_controller.dart';
import '../../../core/app_theme.dart';
import '../../../core/formatters.dart';
import '../../../core/widgets/help_sheet.dart';
import '../../help/views/faq_screen.dart';
import '../../help/views/guide_screen.dart';

/// Classic iOS/Apple-style grouped Settings screen featuring Guide, FAQ, and quiet controls.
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
  bool _showRates = false;
  bool _showSplitEditor = false;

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
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 32),
        children: [
          // 1. Learning, Instructions & FAQ
          _SectionLabel(text: 'ПОМОЩЬ И ОБУЧЕНИЕ'),
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                ListTile(
                  leading: Icon(Icons.menu_book_outlined, color: c.primary),
                  title: const Text('Инструкция по использованию'),
                  subtitle: const Text('Пошаговое знакомство за 1 минуту'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const GuideScreen(),
                    ),
                  ),
                ),
                Divider(height: 1, indent: 56, color: c.border),
                ListTile(
                  leading: Icon(Icons.quiz_outlined, color: c.primary),
                  title: const Text('Частые вопросы (FAQ)'),
                  subtitle: const Text('Ответы о формулах, налогах и курсах'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const FaqScreen(),
                    ),
                  ),
                ),
                Divider(height: 1, indent: 56, color: c.border),
                ListTile(
                  leading: Icon(Icons.info_outline_rounded, color: c.primary),
                  title: const Text('О формуле расчёта'),
                  subtitle: const Text('Как считается доход до налога'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () =>
                      showHelpTopicSheet(context, HelpTopic.requiredIncome),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // 2. Finance, Currency & Tax
          _SectionLabel(text: 'ФИНАНСЫ И ВАЛЮТА'),
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                ListTile(
                  leading: Icon(
                    Icons.currency_exchange_rounded,
                    color: c.textSecondary,
                  ),
                  title: const Text('Основная валюта'),
                  trailing: Text(
                    '${primary.code} (${primary.symbol})',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: c.primary,
                    ),
                  ),
                  onTap: () => _pickPrimaryCurrency(context, controller),
                ),
                Divider(height: 1, indent: 56, color: c.border),
                ListTile(
                  leading: Icon(Icons.sync_rounded, color: c.textSecondary),
                  title: const Text('Курсы валют'),
                  subtitle: Text(
                    '${rates.source} · ${AppFormatters.dateTime(rates.updatedAt)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const InfoHelpButton(
                        topic: HelpTopic.currencyRates,
                        size: 18,
                      ),
                      Icon(
                        _showRates
                            ? Icons.keyboard_arrow_up_rounded
                            : Icons.keyboard_arrow_down_rounded,
                        color: c.textSecondary,
                      ),
                    ],
                  ),
                  onTap: () => setState(() => _showRates = !_showRates),
                ),
                if (_showRates) ...[
                  Divider(height: 1, color: c.border),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
                    child: Column(
                      children: [
                        for (final item in rateDisplayItems)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 5),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    '${item.unit.round()} ${item.currency.code} · ${item.currency.shortNameRu}',
                                    style: Theme.of(context).textTheme.bodyMedium,
                                  ),
                                ),
                                Text(
                                  '${AppFormatters.rate(rates.convert(item.unit, from: item.currency, to: primary))} ${primary.symbol}',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    fontFeatures: [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: controller.isRefreshingRates
                                ? null
                                : () => controller.refreshRates(
                                      userInitiated: true,
                                    ),
                            icon: controller.isRefreshingRates
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(Icons.refresh_rounded, size: 18),
                            label: const Text('Обновить курсы сейчас'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                Divider(height: 1, indent: 56, color: c.border),
                ListTile(
                  leading:
                      Icon(Icons.calculate_outlined, color: c.textSecondary),
                  title: const Text('Налог по умолчанию'),
                  trailing: Text(
                    s.taxRegime.shortLabel,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: c.primary,
                    ),
                  ),
                  onTap: () => _pickTaxRegime(context, controller),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // 3. Auto-distribution rules
          _SectionLabel(text: 'АВТОРАСПРЕДЕЛЕНИЕ ДОХОДА'),
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                ListTile(
                  leading: Icon(
                    Icons.pie_chart_outline_rounded,
                    color: c.textSecondary,
                  ),
                  title: const Text('Текущее правило'),
                  subtitle: Text(
                    'Цель ${s.splitMainGoalPct}% · Резерв ${s.splitEmergencyPct}% · Расходы ${s.splitExpensesPct}%',
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const InfoHelpButton(
                        topic: HelpTopic.autoSplit,
                        size: 18,
                      ),
                      Icon(
                        _showSplitEditor
                            ? Icons.keyboard_arrow_up_rounded
                            : Icons.keyboard_arrow_down_rounded,
                        color: c.textSecondary,
                      ),
                    ],
                  ),
                  onTap: () =>
                      setState(() => _showSplitEditor = !_showSplitEditor),
                ),
                if (_showSplitEditor) ...[
                  Divider(height: 1, color: c.border),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: [
                            ActionChip(
                              label: const Text('50 / 20 / 30'),
                              onPressed: () => _setPreset(50, 20, 30),
                            ),
                            ActionChip(
                              label: const Text('60 / 20 / 20'),
                              onPressed: () => _setPreset(60, 20, 20),
                            ),
                            ActionChip(
                              label: const Text('35 / 35 / 30'),
                              onPressed: () => _setPreset(35, 35, 30),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        _SliderLine(
                          label: 'Основная цель',
                          pct: _mainPct,
                          color: c.primary,
                          max: 100,
                          onChanged: (v) => _updateMain(v.round()),
                        ),
                        _SliderLine(
                          label: 'Резервный фонд',
                          pct: _emergencyPct,
                          color: c.teal,
                          max: (100 - _mainPct).toDouble(),
                          onChanged: (v) => _updateEmergency(v.round()),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'Текущие расходы (остаток)',
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                              ),
                              Text(
                                '$_expensesPct%',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        FilledButton(
                          onPressed: () {
                            controller.setAutoSplit(
                              mainGoalPct: _mainPct,
                              emergencyPct: _emergencyPct,
                              expensesPct: _expensesPct,
                            );
                            setState(() => _showSplitEditor = false);
                          },
                          child: const Text('Сохранить'),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 20),

          // 4. App Preferences
          _SectionLabel(text: 'ПРИЛОЖЕНИЕ'),
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Тема оформления',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: SegmentedButton<ThemeMode>(
                          showSelectedIcon: false,
                          segments: const [
                            ButtonSegment(
                              value: ThemeMode.system,
                              label: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text('Авто'),
                              ),
                            ),
                            ButtonSegment(
                              value: ThemeMode.light,
                              label: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text('Светлая'),
                              ),
                            ),
                            ButtonSegment(
                              value: ThemeMode.dark,
                              label: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text('Тёмная'),
                              ),
                            ),
                          ],
                          selected: {s.themeMode},
                          onSelectionChanged: (sel) =>
                              controller.setThemeMode(sel.first),
                        ),
                      ),
                    ],
                  ),
                ),
                Divider(height: 1, color: c.border),
                SwitchListTile(
                  value: s.remindersEnabled,
                  onChanged: (enabled) =>
                      controller.setReminders(enabled: enabled),
                  title: const Text(
                    'Напоминание отложить',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
                  ),
                  subtitle: Text(
                    'Ежедневно в ${AppFormatters.time(s.reminderHour, s.reminderMinute)}',
                  ),
                ),
                if (s.remindersEnabled) ...[
                  Divider(height: 1, indent: 16, color: c.border),
                  ListTile(
                    title: const Text('Время напоминания'),
                    trailing: Text(
                      AppFormatters.time(s.reminderHour, s.reminderMinute),
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: c.primary,
                      ),
                    ),
                    onTap: () async {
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
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 20),

          // 5. Data & Privacy
          _SectionLabel(text: 'ДАННЫЕ И ПРИВАТНОСТЬ'),
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                const ListTile(
                  leading: Icon(Icons.lock_outline_rounded),
                  title: Text('Хранение на устройстве'),
                  subtitle: Text(
                    'Все цели и расходы сохраняются локально в SQLite.',
                  ),
                ),
                Divider(height: 1, indent: 56, color: c.border),
                ListTile(
                  leading: const Icon(Icons.restore_rounded),
                  title: const Text('Загрузить демо-пример'),
                  onTap: () async {
                    await controller.restoreDemoData();
                    _syncFromController();
                  },
                ),
                Divider(height: 1, indent: 56, color: c.border),
                ListTile(
                  leading: Icon(
                    Icons.delete_outline_rounded,
                    color: c.danger,
                  ),
                  title: Text(
                    'Очистить все данные',
                    style: TextStyle(color: c.danger),
                  ),
                  onTap: () => _confirmReset(context, controller),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Center(
            child: Text(
              'Finora v2.0.0 · Спокойные финансы',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }

  void _pickPrimaryCurrency(BuildContext context, AppController controller) {
    showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: context.pocket.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        final c = ctx.pocket;
        return ListView(
          shrinkWrap: true,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
              child: Text(
                'Основная валюта',
                style: Theme.of(ctx).textTheme.titleLarge,
              ),
            ),
            for (final cur in AppCurrency.values)
              ListTile(
                title: Text('${cur.code} · ${cur.nameRu}'),
                trailing: controller.settings.primaryCurrency == cur
                    ? Icon(Icons.check_rounded, color: c.primary)
                    : null,
                onTap: () {
                  controller.setPrimaryCurrency(cur);
                  Navigator.of(ctx).pop();
                },
              ),
            const SizedBox(height: 12),
          ],
        );
      },
    );
  }

  void _pickTaxRegime(BuildContext context, AppController controller) {
    showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: context.pocket.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          child: RadioGroup<TaxRegime>(
            groupValue: controller.settings.taxRegime,
            onChanged: (val) {
              if (val != null) {
                controller.setTaxRegime(val);
                Navigator.of(ctx).pop();
              }
            },
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Налог по умолчанию',
                  style: Theme.of(ctx).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                for (final regime in TaxRegime.values)
                  RadioListTile<TaxRegime>(
                    contentPadding: EdgeInsets.zero,
                    value: regime,
                    title: Text(regime.label),
                    subtitle: Text(
                      regime.description,
                      style: Theme.of(ctx).textTheme.bodySmall,
                    ),
                  ),
              ],
            ),
          ),
        );
      },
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
          'Цели, расходы и история операций будут удалены с устройства. Курсы и настройки останутся.',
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

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 6),
      child: Text(text, style: Theme.of(context).textTheme.labelMedium),
    );
  }
}

class _SliderLine extends StatelessWidget {
  const _SliderLine({
    required this.label,
    required this.pct,
    required this.color,
    required this.max,
    required this.onChanged,
  });

  final String label;
  final int pct;
  final Color color;
  final double max;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
            Text(
              '$pct%',
              style: TextStyle(fontWeight: FontWeight.w700, color: color),
            ),
          ],
        ),
        Slider(
          value: pct.toDouble().clamp(0, max),
          min: 0,
          max: max <= 0 ? 1 : max,
          activeColor: color,
          onChanged: max <= 0 ? null : onChanged,
        ),
      ],
    );
  }
}
