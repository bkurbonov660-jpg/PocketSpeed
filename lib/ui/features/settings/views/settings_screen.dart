import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/app_currency.dart';
import '../../../core/app_controller.dart';
import '../../../core/app_theme.dart';
import '../../../core/formatters.dart';
import '../../../core/widgets/help_sheet.dart';
import '../../help/views/faq_screen.dart';
import '../../help/views/guide_screen.dart';
import '../../help/views/legal_screen.dart';

/// Clean, compact «Ещё» screen with Help, Guide, FAQ, Privacy Policy, User Agreement, and settings.
/// Zero demo mode buttons!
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
  bool _showSplit = false;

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

  void _setPreset(int main, int em, int exp) {
    setState(() {
      _mainPct = main;
      _emergencyPct = em;
      _expensesPct = exp;
    });
    widget.controller.setAutoSplit(
      mainGoalPct: main,
      emergencyPct: em,
      expensesPct: exp,
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.pocket;
    final controller = widget.controller;
    final s = controller.settings;
    final rates = controller.rates;
    final primary = s.primaryCurrency;

    final rateItems = [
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
      appBar: AppBar(title: const Text('Ещё')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
        children: [
          Text(
            'Валюта, правила деления дохода, подсказки и документы.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 14),

          const _Header('ПОМОЩЬ И ОБУЧЕНИЕ'),
          _GroupCard(
            children: [
              ListTile(
                dense: true,
                leading: Icon(Icons.menu_book_outlined, color: c.primary),
                title: const Text('Как пользоваться'),
                subtitle: const Text('Короткая инструкция по шагам'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const GuideScreen()),
                ),
              ),
              Divider(height: 1, indent: 54, color: c.border),
              ListTile(
                dense: true,
                leading: Icon(Icons.quiz_outlined, color: c.primary),
                title: const Text('Частые вопросы (FAQ)'),
                subtitle: const Text('Простые ответы и поиск'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const FaqScreen()),
                ),
              ),
              Divider(height: 1, indent: 54, color: c.border),
              ListTile(
                dense: true,
                leading: Icon(Icons.help_outline_rounded, color: c.primary),
                title: const Text('Как считается план?'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () =>
                    showHelpTopicSheet(context, HelpTopic.requiredIncome),
              ),
            ],
          ),
          const SizedBox(height: 16),

          const _Header('ДЕНЬГИ'),
          _GroupCard(
            children: [
              ListTile(
                dense: true,
                leading: Icon(
                  Icons.currency_exchange_rounded,
                  color: c.textSecondary,
                ),
                title: const Text('Основная валюта'),
                trailing: Text(
                  '${primary.code} ${primary.symbol}',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: c.primary,
                  ),
                ),
                onTap: () => _pickCurrency(context, controller),
              ),
              Divider(height: 1, indent: 54, color: c.border),
              ListTile(
                dense: true,
                leading: Icon(Icons.sync_rounded, color: c.textSecondary),
                title: const Text('Курсы валют'),
                subtitle: Text(
                  rates.isFallback ? 'Базовый курс' : rates.source,
                ),
                trailing: Icon(
                  _showRates
                      ? Icons.keyboard_arrow_up_rounded
                      : Icons.keyboard_arrow_down_rounded,
                  color: c.textSecondary,
                ),
                onTap: () => setState(() => _showRates = !_showRates),
              ),
              if (_showRates)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                  child: Column(
                    children: [
                      for (final item in rateItems)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 3),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '${item.unit.round()} ${item.currency.code}',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ),
                              Text(
                                '${AppFormatters.rate(rates.convert(item.unit, from: item.currency, to: primary))} ${primary.symbol}',
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                  fontFeatures: [FontFeature.tabularFigures()],
                                ),
                              ),
                            ],
                          ),
                        ),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(0, 42),
                          ),
                          onPressed: controller.isRefreshingRates
                              ? null
                              : () => controller.refreshRates(
                                    userInitiated: true,
                                  ),
                          child: Text(
                            controller.isRefreshingRates
                                ? 'Обновляем…'
                                : 'Обновить курсы',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              Divider(height: 1, indent: 54, color: c.border),
              ListTile(
                dense: true,
                leading: Icon(
                  Icons.pie_chart_outline_rounded,
                  color: c.textSecondary,
                ),
                title: const Text('Делить доход'),
                subtitle: Text(
                  '${s.splitMainGoalPct}% мечта · ${s.splitEmergencyPct}% заначка · ${s.splitExpensesPct}% жизнь',
                ),
                trailing: Icon(
                  _showSplit
                      ? Icons.keyboard_arrow_up_rounded
                      : Icons.keyboard_arrow_down_rounded,
                  color: c.textSecondary,
                ),
                onTap: () => setState(() => _showSplit = !_showSplit),
              ),
              if (_showSplit)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Wrap(
                        spacing: 6,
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
                            label: const Text('40 / 30 / 30'),
                            onPressed: () => _setPreset(40, 30, 30),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Мечта: $_mainPct% · Заначка: $_emergencyPct% · Жизнь: $_expensesPct%',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      Slider(
                        value: _mainPct.toDouble(),
                        min: 10,
                        max: 80,
                        divisions: 14,
                        onChanged: (v) {
                          final m = v.round();
                          final rest = 100 - m;
                          final em = (rest * 0.4).round();
                          setState(() {
                            _mainPct = m;
                            _emergencyPct = em;
                            _expensesPct = rest - em;
                          });
                        },
                      ),
                      FilledButton(
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(0, 44),
                        ),
                        onPressed: () {
                          controller.setAutoSplit(
                            mainGoalPct: _mainPct,
                            emergencyPct: _emergencyPct,
                            expensesPct: _expensesPct,
                          );
                          setState(() => _showSplit = false);
                        },
                        child: const Text('Сохранить'),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),

          const _Header('ВИД И НАПОМИНАНИЯ'),
          _GroupCard(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Тема',
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      children: [
                        ChoiceChip(
                          label: const Text('Авто'),
                          selected: s.themeMode == ThemeMode.system,
                          onSelected: (_) =>
                              controller.setThemeMode(ThemeMode.system),
                        ),
                        ChoiceChip(
                          label: const Text('Светлая'),
                          selected: s.themeMode == ThemeMode.light,
                          onSelected: (_) =>
                              controller.setThemeMode(ThemeMode.light),
                        ),
                        ChoiceChip(
                          label: const Text('Тёмная'),
                          selected: s.themeMode == ThemeMode.dark,
                          onSelected: (_) =>
                              controller.setThemeMode(ThemeMode.dark),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Divider(height: 1, color: c.border),
              SwitchListTile(
                dense: true,
                value: s.remindersEnabled,
                onChanged: (v) => controller.setReminders(enabled: v),
                title: const Text('Напоминать каждый день'),
                subtitle: Text(
                  'В ${AppFormatters.time(s.reminderHour, s.reminderMinute)}',
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          const _Header('ДОКУМЕНТЫ'),
          _GroupCard(
            children: [
              ListTile(
                dense: true,
                leading: Icon(Icons.privacy_tip_outlined, color: c.textSecondary),
                title: const Text('Политика конфиденциальности'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) =>
                        const LegalScreen(type: LegalDocType.privacy),
                  ),
                ),
              ),
              Divider(height: 1, indent: 54, color: c.border),
              ListTile(
                dense: true,
                leading: Icon(Icons.description_outlined, color: c.textSecondary),
                title: const Text('Пользовательское соглашение'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const LegalScreen(type: LegalDocType.terms),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          const _Header('ДАННЫЕ'),
          _GroupCard(
            children: [
              ListTile(
                dense: true,
                leading: Icon(Icons.delete_outline_rounded, color: c.danger),
                title: Text(
                  'Удалить всё и начать заново',
                  style: TextStyle(color: c.danger),
                ),
                onTap: () => _confirmReset(context, controller),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Center(
            child: Text(
              'Finora v4.1 · все данные только на телефоне',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }

  void _pickCurrency(BuildContext context, AppController controller) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: context.pocket.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => ListView(
        shrinkWrap: true,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: Text(
              'Основная валюта',
              style: Theme.of(ctx).textTheme.titleLarge,
            ),
          ),
          for (final cur in AppCurrency.values)
            ListTile(
              dense: true,
              title: Text('${cur.code} · ${cur.nameRu}'),
              trailing: controller.settings.primaryCurrency == cur
                  ? Icon(Icons.check_rounded, color: ctx.pocket.primary)
                  : null,
              onTap: () {
                controller.setPrimaryCurrency(cur);
                Navigator.of(ctx).pop();
              },
            ),
          SizedBox(height: sheetBottomPadding(ctx, min: 16)),
        ],
      ),
    );
  }

  Future<void> _confirmReset(
    BuildContext context,
    AppController controller,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: ctx.pocket.card,
        title: const Text('Очистить всё?'),
        content: const Text(
          'Все цели, траты и записи удалятся с телефона. Можно начать заново.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Отмена'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: ctx.pocket.danger,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Удалить'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await controller.clearAllData();
      _syncFromController();
    }
  }
}

class _Header extends StatelessWidget {
  const _Header(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 6),
      child: Text(text, style: Theme.of(context).textTheme.labelMedium),
    );
  }
}

class _GroupCard extends StatelessWidget {
  const _GroupCard({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: context.pocket.card,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: Column(children: children),
    );
  }
}
