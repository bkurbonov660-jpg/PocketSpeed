import 'package:material_ui/material_ui.dart';

import '../../../core/app_theme.dart';

enum LegalDocType { privacy, terms }

/// Crisp, factual Russian Privacy Policy and User Agreement tailored to Finora's
/// local-only architecture (zero cloud servers, zero tracking SDKs).
class LegalScreen extends StatelessWidget {
  const LegalScreen({super.key, required this.type});

  final LegalDocType type;

  @override
  Widget build(BuildContext context) {
    final isPrivacy = type == LegalDocType.privacy;
    final title = isPrivacy
        ? 'Политика конфиденциальности'
        : 'Пользовательское соглашение';
    final sections = isPrivacy ? _privacySections : _termsSections;
    final c = context.pocket;

    return Scaffold(
      appBar: AppBar(title: Text(title, overflow: TextOverflow.ellipsis)),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          16,
          6,
          16,
          MediaQuery.viewPaddingOf(context).bottom + 24,
        ),
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: c.card,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Приложение Finora (com.finora.app)',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 2),
                Text(
                  'Редакция от 26 декабря 2026 г.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          for (final section in sections) ...[
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: c.card,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    section.heading,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    section.body,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: c.textPrimary.withValues(alpha: 0.88),
                          height: 1.48,
                        ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}

class _LegalSection {
  const _LegalSection(this.heading, this.body);
  final String heading;
  final String body;
}

const _privacySections = [
  _LegalSection(
    '1. Общие положения',
    'Настоящая Политика конфиденциальности описывает порядок обработки данных в мобильном приложении Finora (далее — «Приложение»). '
        'Приложение разработано по принципу локального хранения: мы не создаём учётные записи и не собираем персональные данные на собственных серверах.',
  ),
  _LegalSection(
    '2. Какие данные хранятся и где',
    'Все данные, которые вы вводите (финансовые цели, суммы накоплений, регулярные и разовые траты, доходы, история операций, '
        'выбранная валюта, налоговый режим и правила распределения), сохраняются исключительно в локальной базе данных SQLite на вашем устройстве. '
        'Разработчик не имеет доступа к этим сведениям.',
  ),
  _LegalSection(
    '3. Сетевые запросы',
    'Разрешение на доступ к интернету используется только для получения открытых ежедневных курсов валют (RUB, TJS, UZS, KZT, USD, KRW, CNY) '
        'из публичных источников: ЦБ РФ (cbr-xml-daily.ru) и резервного сервиса open.er-api.com. '
        'Никакие пользовательские суммы, заметки или идентификаторы устройства при этом не передаются.',
  ),
  _LegalSection(
    '4. Аналитика, реклама и третьи лица',
    'Приложение не содержит рекламных модулей, систем поведенческой аналитики, скрытых трекеров или механизмов продажи данных третьим лицам.',
  ),
  _LegalSection(
    '5. Локальные уведомления',
    'Ежедневные напоминания отложить сумму полностью добровольны и планируются локально операционной системой устройства. '
        'Разрешение POST_NOTIFICATIONS запрашивается только при включении переключателя в разделе «Ещё».',
  ),
  _LegalSection(
    '6. Управление данными и удаление',
    'Вы вправе в любой момент изменить или полностью удалить все записи через меню «Ещё → Удалить всё и начать заново». '
        'При удалении Приложения с устройства локальная база данных также удаляется операционной системой.',
  ),
  _LegalSection(
    '7. Изменения политики',
    'При добавлении новых функций (например, облачной синхронизации в будущих версиях) настоящая Политика будет обновлена до ввода таких функций '
        'с явным уведомлением в тексте документа.',
  ),
];

const _termsSections = [
  _LegalSection(
    '1. Принятие условий',
    'Устанавливая и используя мобильное приложение Finora, вы соглашаетесь с условиями настоящего Пользовательского соглашения. '
        'Если вы не согласны с каким-либо пунктом, прекратите использование и удалите Приложение с устройства.',
  ),
  _LegalSection(
    '2. Назначение и лицензия',
    'Finora предоставляется бесплатно для личного некоммерческого планирования бюджета и финансовых целей по принципу «как есть» (as is). '
        'Запрещается использовать Приложение в противоправных целях или выдавать его расчёты за официальные бухгалтерские документы.',
  ),
  _LegalSection(
    '3. Информационный характер расчётов',
    'Все показатели Приложения — включая расчёт необходимого дохода с учётом налога, рекомендуемый размер запаса, '
        'автораспределение и конвертацию валют — носят справочно-информационный характер. '
        'Finora не является банком, брокером, налоговым, юридическим или инвестиционным консультантом. '
        'Точные налоговые ставки и курсы конвертации уточняйте у налогового органа и вашего банка.',
  ),
  _LegalSection(
    '4. Курсы валют',
    'Справочные курсы загружаются из внешних публичных API и кэшируются на устройстве до 24 часов. '
        'При отсутствии связи используются последние сохранённые или базовые значения, которые могут отличаться от фактических рыночных котировок.',
  ),
  _LegalSection(
    '5. Сохранность данных на устройстве',
    'Поскольку данные хранятся только локально в памяти телефона, ответственность за резервное копирование, защиту экрана блокировкой '
        'и последствия удаления Приложения или сброса устройства лежит на пользователе.',
  ),
  _LegalSection(
    '6. Ограничение ответственности',
    'Разработчик не несёт ответственности за прямые или косвенные убытки, возникшие вследствие финансовых решений, принятых на основе расчётов Приложения, '
        'сбоев внешних сервисов курсов валют или потери данных на устройстве.',
  ),
  _LegalSection(
    '7. Обновления соглашения',
    'Актуальная редакция соглашения всегда доступна внутри Приложения в разделе «Ещё → Документы». '
        'Продолжение использования после обновления версии означает принятие обновлённых условий.',
  ),
];
