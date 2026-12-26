import 'package:material_ui/material_ui.dart';

import '../../../core/app_theme.dart';
import '../../../core/widgets/help_sheet.dart';

class GuideScreen extends StatelessWidget {
  const GuideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.pocket;

    const steps = [
      (
        number: '1',
        title: 'Поставьте главную цель',
        body:
            'Перейдите во вкладку «Цели» и нажмите «Новая». Укажите сумму и срок — месяцами, днями или конкретной датой. Всё синхронизируется автоматически.',
        icon: Icons.flag_outlined,
        topic: null,
      ),
      (
        number: '2',
        title: 'Добавьте регулярные расходы',
        body:
            'Во вкладке «Расходы» внесите аренду, коммуналку, продукты и траты на отдых. Разовые покупки можно учитывать отдельно — они не завышают ежемесячный план.',
        icon: Icons.receipt_long_outlined,
        topic: null,
      ),
      (
        number: '3',
        title: 'Выберите налоговый режим',
        body:
            'Укажите НДФЛ 13%, НПД 6%, «Без налога» или свою ставку. Приложение автоматически посчитает, сколько нужно зарабатывать до налогов, чтобы на руки осталась нужная сумма.',
        icon: Icons.calculate_outlined,
        topic: HelpTopic.taxRegime,
      ),
      (
        number: '4',
        title: 'Настройте резервный фонд',
        body:
            'Отдельная копилка «На чёрный день» рекомендует сумму в 3–6 месячных расходов. На экране «Цели» видно, как она влияет на срок основной цели.',
        icon: Icons.shield_outlined,
        topic: HelpTopic.emergencyFund,
      ),
      (
        number: '5',
        title: 'Переключайте валюты в один тап',
        body:
            'Нажмите кнопку валюты в правом верхнем углу (например, «RUB ▾»), чтобы мгновенно увидеть все расчёты в TJS, UZS, KZT, USD, KRW или CNY по актуальному курсу.',
        icon: Icons.currency_exchange_rounded,
        topic: HelpTopic.currencyRates,
      ),
      (
        number: '6',
        title: 'Вносите доходы через автораспределение',
        body:
            'Кнопка «Доход» на главном экране делит поступление по вашему правилу (по умолчанию 50% цель · 20% резерв · 30% расходы) и сразу обновляет прогресс.',
        icon: Icons.pie_chart_outline_rounded,
        topic: HelpTopic.autoSplit,
      ),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Инструкция')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: c.primaryContainer,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                Icon(Icons.lightbulb_outline_rounded, color: c.primary),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Быстрый старт займёт меньше минуты. В интерфейсе можно в любой момент нажать «?» рядом с показателем.',
                    style: TextStyle(
                      fontSize: 14,
                      color: c.textPrimary,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Column(
              children: [
                for (int i = 0; i < steps.length; i++) ...[
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 30,
                          height: 30,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: c.cardTint,
                            borderRadius: BorderRadius.circular(9),
                            border: Border.all(color: c.border),
                          ),
                          child: Text(
                            steps[i].number,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: c.primary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      steps[i].title,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium,
                                    ),
                                  ),
                                  if (steps[i].topic != null)
                                    InfoHelpButton(
                                      topic: steps[i].topic!,
                                      size: 18,
                                    ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                steps[i].body,
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (i < steps.length - 1)
                    Divider(height: 1, indent: 58, color: c.border),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
