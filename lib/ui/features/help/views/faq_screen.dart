import 'package:material_ui/material_ui.dart';

import '../../../core/app_theme.dart';

class _FaqEntry {
  const _FaqEntry({
    required this.question,
    required this.answer,
    required this.category,
  });

  final String question;
  final String answer;
  final String category;
}

class FaqScreen extends StatefulWidget {
  const FaqScreen({super.key});

  @override
  State<FaqScreen> createState() => _FaqScreenState();
}

class _FaqScreenState extends State<FaqScreen> {
  final _searchCtrl = TextEditingController();
  String _query = '';

  static const _entries = [
    _FaqEntry(
      category: 'Расчёты',
      question: 'Как рассчитывается сумма «нужно зарабатывать до налога»?',
      answer:
          'Складываются все ежемесячные потребности чистыми: взнос на цели, резервный фонд (если переключатель включён) и регулярные расходы. Далее сумма делится на (1 − ставка налога). Например, при ставке 13% сумма делится на 0,87.',
    ),
    _FaqEntry(
      category: 'Расчёты',
      question: 'Влияют ли разовые траты на обязательный ежемесячный доход?',
      answer:
          'Нет. Разовые покупки (например, подарок или ремонт) отображаются отдельно как статистика текущего месяца, чтобы не искажать постоянный план и рекомендуемый размер резервного фонда.',
    ),
    _FaqEntry(
      category: 'Налоги',
      question: 'Какую ставку выбрать, если я получаю зарплату на руки?',
      answer:
          'Если все налоги уже удержаны работодателем и вы просто хотите знать, сколько нужно получать на карту — выберите «Без налога (0%)». Для сравнения с зарплатой в вакансиях («гросс») оставьте НДФЛ 13%.',
    ),
    _FaqEntry(
      category: 'Резерв',
      question: 'Сколько денег держать «на чёрный день»?',
      answer:
          'Классическая рекомендация — от 3 до 6 месячных регулярных расходов. На экране «Цели» нажмите «Сумма» на карточке заначки: можно выбрать авторасчёт (3–6 мес.) или задать любую свою сумму и уже накопленный остаток.',
    ),
    _FaqEntry(
      category: 'Валюты',
      question: 'Откуда берутся курсы валют и как часто они обновляются?',
      answer:
          'Finora загружает официальные курсы из ЦБ РФ (daily_json), а при недоступности использует резервный источник open.er-api.com. Данные кэшируются на 24 часа в локальной базе SQLite. Вручную обновить курсы можно в «Настройки → Курсы валют».',
    ),
    _FaqEntry(
      category: 'Валюты',
      question: 'Не потеряются ли суммы при переключении с RUB на TJS или USD?',
      answer:
          'Нет. Каждая цель, расход и операция сохраняются в своей исходной валюте. Переключатель в верхнем углу меняет только отображение и пересчитывает значения на лету.',
    ),
    _FaqEntry(
      category: 'Доходы',
      question: 'Можно ли изменить правило 50 / 20 / 30?',
      answer:
          'Да. В разделе «Настройки → Автораспределение дохода» есть готовые пресеты и ползунки — вы сами задаёте доли основной цели, резерва и текущих расходов (сумма всегда равна 100%).',
    ),
    _FaqEntry(
      category: 'Данные',
      question: 'Где хранятся мои финансовые данные?',
      answer:
          'Только локально на вашем смартфоне в базе SQLite. Finora не отправляет цели, расходы или суммы на сервер — интернет используется исключительно для обновления курсов валют.',
    ),
    _FaqEntry(
      category: 'Расходы',
      question: 'Куда попадают деньги «на жизнь» при добавлении дохода?',
      answer:
          'При добавлении дохода часть суммы автоматически зачисляется в карточку «На расходы в этом месяце» на вкладке «Траты». Там видно, сколько уже отложено и хватает ли на постоянные траты.',
    ),
    _FaqEntry(
      category: 'Расходы',
      question: 'Как работают разовые траты при доходе?',
      answer:
          'Если есть незакрытые разовые покупки, при добавлении дохода появится предупреждение с галочками. Отметьте их — часть дохода сразу закроет выбранные траты, а остаток разделится на цель, заначку и жизнь.',
    ),
    _FaqEntry(
      category: 'Планирование',
      question: 'Зачем кнопка «Что если?» на главной и в целях?',
      answer:
          'Она показывает, на сколько дней раньше (или позже) вы достигнете цели, если будете откладывать больше или меньше в день. Понравившуюся дату можно применить в одно нажатие.',
    ),
    _FaqEntry(
      category: 'Мотивация',
      question: 'Что если я пропущу день накоплений?',
      answer:
          'Ничего страшного — никаких штрафов или предупреждений нет. Просто продолжайте в удобном ритме. Даже маленькое пополнение возвращает серию дней.',
    ),
  ];

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.pocket;
    final q = _query.trim().toLowerCase();
    final filtered = q.isEmpty
        ? _entries
        : _entries
            .where(
              (e) =>
                  e.question.toLowerCase().contains(q) ||
                  e.answer.toLowerCase().contains(q) ||
                  e.category.toLowerCase().contains(q),
            )
            .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Частые вопросы (FAQ)')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
            child: TextField(
              controller: _searchCtrl,
              decoration: InputDecoration(
                hintText: 'Поиск по вопросам…',
                prefixIcon: const Icon(Icons.search_rounded, size: 20),
                suffixIcon: _query.isNotEmpty
                    ? IconButton(
                        tooltip: 'Очистить поиск',
                        icon: const Icon(Icons.close_rounded, size: 18),
                        onPressed: () {
                          _searchCtrl.clear();
                          setState(() => _query = '');
                        },
                      )
                    : null,
              ),
              onChanged: (val) => setState(() => _query = val),
            ),
          ),
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        'По запросу «$_query» ничего не найдено.',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 2, 16, 28),
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final entry = filtered[index];
                      return Card(
                        clipBehavior: Clip.antiAlias,
                        child: Theme(
                          data: Theme.of(context).copyWith(
                            dividerColor: Colors.transparent,
                          ),
                          child: ExpansionTile(
                            tilePadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 4,
                            ),
                            childrenPadding: const EdgeInsets.fromLTRB(
                              16,
                              0,
                              16,
                              16,
                            ),
                            expandedAlignment: Alignment.centerLeft,
                            title: Text(
                              entry.question,
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: c.textPrimary,
                              ),
                            ),
                            subtitle: Text(
                              entry.category,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            children: [
                              Text(
                                entry.answer,
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
