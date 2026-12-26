import 'package:material_ui/material_ui.dart';

/// Supported currencies required by PocketSpeed.
enum AppCurrency {
  rub(
    code: 'RUB',
    symbol: '₽',
    nameRu: 'Российский рубль',
    shortNameRu: 'Рубли',
    flag: '🇷🇺',
    decimals: 0,
    defaultRubPerUnit: 1.0,
  ),
  tjs(
    code: 'TJS',
    symbol: 'с.',
    nameRu: 'Таджикский сомони',
    shortNameRu: 'Сомони',
    flag: '🇹🇯',
    decimals: 2,
    defaultRubPerUnit: 8.84865,
  ),
  uzs(
    code: 'UZS',
    symbol: 'сўм',
    nameRu: 'Узбекский сум',
    shortNameRu: 'Сумы',
    flag: '🇺🇿',
    decimals: 0,
    defaultRubPerUnit: 0.0067209,
  ),
  kzt(
    code: 'KZT',
    symbol: '₸',
    nameRu: 'Казахстанский тенге',
    shortNameRu: 'Тенге',
    flag: '🇰🇿',
    decimals: 0,
    defaultRubPerUnit: 0.178351,
  ),
  usd(
    code: 'USD',
    symbol: r'$',
    nameRu: 'Доллар США',
    shortNameRu: 'Доллары',
    flag: '🇺🇸',
    decimals: 2,
    defaultRubPerUnit: 81.904,
  ),
  krw(
    code: 'KRW',
    symbol: '₩',
    nameRu: 'Корейская вона',
    shortNameRu: 'Воны',
    flag: '🇰🇷',
    decimals: 0,
    defaultRubPerUnit: 0.0612046,
  ),
  cny(
    code: 'CNY',
    symbol: '¥',
    nameRu: 'Китайский юань',
    shortNameRu: 'Юани',
    flag: '🇨🇳',
    decimals: 2,
    defaultRubPerUnit: 12.2364,
  );

  const AppCurrency({
    required this.code,
    required this.symbol,
    required this.nameRu,
    required this.shortNameRu,
    required this.flag,
    required this.decimals,
    required this.defaultRubPerUnit,
  });

  final String code;
  final String symbol;
  final String nameRu;
  final String shortNameRu;
  final String flag;
  final int decimals;

  /// Baseline offline rate: how many Russian rubles equal 1 unit of this currency.
  final double defaultRubPerUnit;

  static AppCurrency fromCode(String? code) {
    final normalized = (code ?? '').trim().toUpperCase();
    for (final currency in AppCurrency.values) {
      if (currency.code == normalized) return currency;
    }
    return AppCurrency.rub;
  }

  /// Default map of RUB per 1 unit seeded from CBR 2026-12-26 rates.
  static Map<AppCurrency, double> defaultRates() {
    return {
      for (final currency in AppCurrency.values)
        currency: currency.defaultRubPerUnit,
    };
  }

  /// Converts [amount] from [from] to [to] using a RUB-per-unit rate table.
  static double convert({
    required double amount,
    required AppCurrency from,
    required AppCurrency to,
    required Map<AppCurrency, double> rubPerUnit,
  }) {
    if (from == to) return amount;
    final fromRate = rubPerUnit[from] ?? from.defaultRubPerUnit;
    final toRate = rubPerUnit[to] ?? to.defaultRubPerUnit;
    if (toRate <= 0) return amount;
    return amount * fromRate / toRate;
  }
}

/// Helper to return a calm semantic icon/color metadata for currency badges.
extension AppCurrencyStyle on AppCurrency {
  Color get accentColor {
    switch (this) {
      case AppCurrency.rub:
        return const Color(0xFF0F5E8C);
      case AppCurrency.tjs:
        return const Color(0xFF0B7A75);
      case AppCurrency.uzs:
        return const Color(0xFF15738F);
      case AppCurrency.kzt:
        return const Color(0xFF137A55);
      case AppCurrency.usd:
        return const Color(0xFF1A6B5C);
      case AppCurrency.krw:
        return const Color(0xFF285E8E);
      case AppCurrency.cny:
        return const Color(0xFF0D6E8A);
    }
  }
}

/// Snapshot of cached exchange rates persisted in SQLite.
class ExchangeRateSnapshot {
  const ExchangeRateSnapshot({
    required this.rubPerUnit,
    required this.updatedAt,
    required this.source,
    this.isFallback = false,
  });

  final Map<AppCurrency, double> rubPerUnit;
  final DateTime updatedAt;
  final String source;
  final bool isFallback;

  bool get isStale => DateTime.now().difference(updatedAt) >= const Duration(hours: 24);

  double rateFor(AppCurrency currency) {
    return rubPerUnit[currency] ?? currency.defaultRubPerUnit;
  }

  double convert(double amount, {required AppCurrency from, required AppCurrency to}) {
    return AppCurrency.convert(
      amount: amount,
      from: from,
      to: to,
      rubPerUnit: rubPerUnit,
    );
  }

  /// Cross-rate: how many units of [quote] correspond to 1 unit of [base].
  double crossRate(AppCurrency base, AppCurrency quote) {
    return convert(1.0, from: base, to: quote);
  }

  factory ExchangeRateSnapshot.fallback() {
    return ExchangeRateSnapshot(
      rubPerUnit: AppCurrency.defaultRates(),
      updatedAt: DateTime(2026, 12, 26, 11, 30),
      source: 'Базовый офлайн-курс ЦБ РФ',
      isFallback: true,
    );
  }
}
