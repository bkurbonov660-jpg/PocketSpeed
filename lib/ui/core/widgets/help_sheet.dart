import 'package:material_ui/material_ui.dart';

import '../app_theme.dart';

/// Concise, plain-language contextual help topics for `?` / `!?` buttons across Finora.
enum HelpTopic {
  requiredIncome(
    title: 'Как считается нужный доход',
    summary:
        'Приложение складывает всё, что вам нужно на руки каждый месяц: взнос на цели, резервный фонд (если включён) и регулярные расходы. Затем пересчитывает сумму до вычета налога.',
    formula: '(Цели + Резерв + Расходы) ÷ (1 − ставка налога)',
    example:
        'Если на руки нужно 100 000 ₽ при НДФЛ 13%, то до налога требуется 100 000 ÷ 0,87 ≈ 114 943 ₽ в месяц.',
    tip: 'В неделю и в день — это та же сумма, поделённая на 4,345 недели и 30,44 дня.',
  ),
  emergencyFund(
    title: 'Зачем нужен резервный фонд',
    summary:
        'Финансовая подушка «на чёрный день» защищает вашу основную цель. Если возникнут непредвиденные траты, вам не придётся снимать накопления на квартиру или брать кредит.',
    formula: 'Рекомендуемый размер = 3–6 × регулярные расходы/мес.',
    example:
        'При расходах 50 000 ₽/мес. подушка на 6 месяцев — это 300 000 ₽. Если копить её 12 месяцев, достаточно ~25 000 ₽/мес.',
    tip: 'Нажмите «Сумма» в карточке заначки, чтобы задать любую свою сумму или переключиться на авторасчёт от расходов.',
  ),
  taxRegime(
    title: 'Какой налоговый режим выбрать',
    summary:
        'Ставка нужна только для расчёта «грязного» дохода — сколько заработать до налогов, чтобы нужная сумма осталась на руках.',
    formula: 'НДФЛ 13% • Самозанятость (НПД 6%) • Без налога 0% • Своя ставка',
    example:
        'Если вы получаете зарплату на карту уже после налогов и знаете точную сумму на руки — выберите «Без налога (0%)».',
    tip: 'Для других стран или индивидуального налога выберите «Своя ставка» и задайте нужный процент.',
  ),
  autoSplit(
    title: 'Как работает автораспределение',
    summary:
        'Когда вы вносите доход, Finora автоматически предлагает разделить его на три части: основная цель, резервный фонд и текущие расходы.',
    formula: 'По умолчанию: 50% цель · 20% резерв · 30% расходы',
    example:
        'При доходе 100 000 ₽ программа сразу добавит 50 000 ₽ в основную цель, 20 000 ₽ в резерв и оставит 30 000 ₽ на жизнь.',
    tip: 'Проценты всегда можно поменять в Настройках или отключить автораспределение для конкретного поступления.',
  ),
  currencyRates(
    title: 'Мультивалютность и курсы',
    summary:
        'Каждая цель и трата хранится в своей исходной валюте, поэтому переключение RUB / TJS / UZS / KZT / USD / KRW / CNY ничего не ломает и не искажает при округлении.',
    formula: 'Источники: ЦБ РФ (daily_json) и open.er-api.com',
    example:
        'Курсы кэшируются на 24 часа в локальной базе SQLite — приложение работает быстро даже без интернета.',
    tip: 'Нажмите «Обновить» в Настройках → Курсы валют, чтобы загрузить свежие значения прямо сейчас.',
  ),
  streakAndMilestones(
    title: 'Серия дней и вехи без стресса',
    summary:
        'Поведенческие исследования показывают: небольшие промежуточные награды (10%, 25%, 50%, 75%) помогают двигаться к большой цели гораздо спокойнее, чем ожидание финала.',
    formula: 'Любое пополнение сегодня продлевает вашу серию.',
    example:
        'Если день пропущен — ничего страшного. Счётчик просто спокойно начнётся заново, без штрафов и чувства вины.',
    tip: 'Все суммы и сроки можно менять в любой момент — план подстраивается под вашу жизнь.',
  );

  const HelpTopic({
    required this.title,
    required this.summary,
    required this.formula,
    required this.example,
    required this.tip,
  });

  final String title;
  final String summary;
  final String formula;
  final String example;
  final String tip;
}

/// Quiet, understated `?` button that opens a clear contextual explanation sheet.
class InfoHelpButton extends StatelessWidget {
  const InfoHelpButton({
    super.key,
    required this.topic,
    this.size = 18,
  });

  final HelpTopic topic;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.pocket;
    return IconButton(
      tooltip: 'Пояснение: ${topic.title}',
      visualDensity: VisualDensity.compact,
      padding: const EdgeInsets.all(6),
      constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
      icon: Icon(
        Icons.help_outline_rounded,
        size: size,
        color: c.textSecondary,
      ),
      onPressed: () => showHelpTopicSheet(context, topic),
    );
  }
}

Future<void> showHelpTopicSheet(BuildContext context, HelpTopic topic) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: context.pocket.card,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) {
      final c = ctx.pocket;
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Icon(Icons.info_outline_rounded, color: c.teal, size: 22),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          topic.title,
                          style: Theme.of(ctx).textTheme.titleLarge,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    topic.summary,
                    style: Theme.of(ctx).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: c.cardTint,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: c.border),
                    ),
                    child: Text(
                      topic.formula,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: c.primary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Пример: ${topic.example}',
                    style: Theme.of(ctx).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: c.goldContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'Совет: ${topic.tip}',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: c.gold,
                        height: 1.38,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              20,
              10,
              20,
              sheetBottomPadding(ctx, min: 20),
            ),
            child: FilledButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Понятно'),
            ),
          ),
        ],
      );
    },
  );
}

/// Quick overview sheet opened from the header `?` button on the Home screen.
Future<void> showQuickOverviewSheet(
  BuildContext context, {
  required VoidCallback onOpenGuide,
  required VoidCallback onOpenFaq,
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
    builder: (ctx) {
      final c = ctx.pocket;
      return SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20, 4, 20, sheetBottomPadding(ctx, min: 24)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Подсказки и обучение',
              style: Theme.of(ctx).textTheme.titleLarge,
            ),
            const SizedBox(height: 6),
            Text(
              'Нажимайте значок «?» рядом с любым показателем, чтобы увидеть простое объяснение с примером.',
              style: Theme.of(ctx).textTheme.bodyMedium,
            ),
            const SizedBox(height: 14),
            Material(
              color: c.cardTint,
              borderRadius: BorderRadius.circular(16),
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  ListTile(
                    leading: Icon(Icons.menu_book_rounded, color: c.primary),
                    title: const Text('Инструкция по использованию'),
                    subtitle: const Text('Пошаговый старт за 1 минуту'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () {
                      Navigator.of(ctx).pop();
                      onOpenGuide();
                    },
                  ),
                  Divider(height: 1, indent: 56, color: c.border),
                  ListTile(
                    leading: Icon(Icons.quiz_outlined, color: c.teal),
                    title: const Text('Частые вопросы (FAQ)'),
                    subtitle: const Text('Ответы о формулах, налогах и валютах'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () {
                      Navigator.of(ctx).pop();
                      onOpenFaq();
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                ActionChip(
                  label: const Text('Доход и налог ?'),
                  onPressed: () {
                    Navigator.of(ctx).pop();
                    showHelpTopicSheet(context, HelpTopic.requiredIncome);
                  },
                ),
                ActionChip(
                  label: const Text('Заначка ?'),
                  onPressed: () {
                    Navigator.of(ctx).pop();
                    showHelpTopicSheet(context, HelpTopic.emergencyFund);
                  },
                ),
                ActionChip(
                  label: const Text('50 / 20 / 30 ?'),
                  onPressed: () {
                    Navigator.of(ctx).pop();
                    showHelpTopicSheet(context, HelpTopic.autoSplit);
                  },
                ),
              ],
            ),
          ],
        ),
      );
    },
  );
}
