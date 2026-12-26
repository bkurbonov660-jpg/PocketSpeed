import 'package:intl/intl.dart';

import '../../domain/models/app_currency.dart';

/// Locale-aware Russian formatting helpers for currencies, percentages, and dates.
class AppFormatters {
  const AppFormatters._();

  static final NumberFormat _intFormat = NumberFormat('#,##0', 'ru_RU');
  static final NumberFormat _decFormat = NumberFormat('#,##0.00', 'ru_RU');
  static final DateFormat _shortDate = DateFormat('d MMM yyyy', 'ru_RU');
  static final DateFormat _dayMonth = DateFormat('d MMM', 'ru_RU');
  static final DateFormat _timeFormat = DateFormat('HH:mm', 'ru_RU');
  static final DateFormat _dateTime = DateFormat('d MMM, HH:mm', 'ru_RU');

  static String money(
    double amount,
    AppCurrency currency, {
    bool showSign = false,
    bool forceDecimals = false,
  }) {
    final absVal = amount.abs();
    final useDecimals = forceDecimals || (currency.decimals > 0 && absVal < 10000);
    final raw = useDecimals ? _decFormat.format(absVal) : _intFormat.format(absVal.round());
    final sign = amount < 0
        ? '−'
        : showSign && amount > 0
            ? '+'
            : '';
    return '$sign$raw\u00A0${currency.symbol}';
  }

  static String moneyCompact(double amount, AppCurrency currency) {
    final absVal = amount.abs();
    final sign = amount < 0 ? '−' : '';
    if (absVal >= 1000000000) {
      final v = (absVal / 1000000000).toStringAsFixed(1).replaceAll('.', ',');
      return '$sign$v\u00A0млрд\u00A0${currency.symbol}';
    }
    if (absVal >= 1000000) {
      final v = (absVal / 1000000).toStringAsFixed(absVal >= 10000000 ? 1 : 2).replaceAll('.', ',');
      return '$sign$v\u00A0млн\u00A0${currency.symbol}';
    }
    if (absVal >= 100000) {
      final v = (absVal / 1000).round().toString();
      return '$sign$v\u00A0тыс\u00A0${currency.symbol}';
    }
    return money(amount, currency);
  }

  static String rate(double value) {
    if (value >= 100) return value.toStringAsFixed(2).replaceAll('.', ',');
    if (value >= 1) return value.toStringAsFixed(3).replaceAll('.', ',');
    if (value >= 0.01) return value.toStringAsFixed(4).replaceAll('.', ',');
    return value.toStringAsFixed(5).replaceAll('.', ',');
  }

  static String percent(double value) {
    final pct = (value * 100).clamp(0, 999);
    if (pct == pct.roundToDouble()) return '${pct.round()}%';
    return '${pct.toStringAsFixed(1).replaceAll('.', ',')}%';
  }

  static String date(DateTime date) => _shortDate.format(date);

  static String dayMonth(DateTime date) => _dayMonth.format(date);

  static String dateTime(DateTime date) => _dateTime.format(date);

  static String time(int hour, int minute) {
    final dt = DateTime(2026, 1, 1, hour, minute);
    return _timeFormat.format(dt);
  }

  static String daysRu(int days) {
    final n = days.abs() % 100;
    final n1 = n % 10;
    if (n > 10 && n < 20) return '$days дней';
    if (n1 > 1 && n1 < 5) return '$days дня';
    if (n1 == 1) return '$days день';
    return '$days дней';
  }

  static String monthsRu(int months) {
    final n = months.abs() % 100;
    final n1 = n % 10;
    if (n > 10 && n < 20) return '$months мес.';
    if (n1 > 1 && n1 < 5) return '$months мес.';
    if (n1 == 1) return '$months мес.';
    return '$months мес.';
  }

  static double? parseAmount(String input) {
    final cleaned = input
        .replaceAll(' ', '')
        .replaceAll('\u00A0', '')
        .replaceAll(',', '.')
        .trim();
    if (cleaned.isEmpty) return null;
    final parsed = double.tryParse(cleaned);
    if (parsed == null || parsed.isNaN || parsed.isInfinite || parsed < 0) {
      return null;
    }
    return parsed;
  }
}
