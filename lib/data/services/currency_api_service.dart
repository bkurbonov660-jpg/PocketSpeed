import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../domain/models/app_currency.dart';

/// Fetches daily exchange rates from open public APIs (CBR primary, open.er-api fallback).
class CurrencyApiService {
  CurrencyApiService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  static final Uri _cbrUri =
      Uri.parse('https://www.cbr-xml-daily.ru/daily_json.js');
  static final Uri _erApiUri =
      Uri.parse('https://open.er-api.com/v6/latest/RUB');

  Future<ExchangeRateSnapshot> fetchLatestRates() async {
    try {
      final response =
          await _client.get(_cbrUri).timeout(const Duration(seconds: 8));
      if (response.statusCode == 200) {
        final snapshot = parseCbrJson(response.body);
        if (snapshot != null) return snapshot;
      }
    } catch (_) {
      // Fall through to secondary API.
    }

    try {
      final response =
          await _client.get(_erApiUri).timeout(const Duration(seconds: 8));
      if (response.statusCode == 200) {
        final snapshot = parseErApiJson(response.body);
        if (snapshot != null) return snapshot;
      }
    } catch (_) {
      // Handled by caller fallback.
    }

    throw const CurrencyFetchException(
      'Не удалось обновить курсы. Используются сохранённые значения.',
    );
  }

  /// Parses Central Bank of Russia daily JSON feed into RUB-per-1-unit rates.
  static ExchangeRateSnapshot? parseCbrJson(String rawBody) {
    final decoded = jsonDecode(rawBody);
    if (decoded is! Map<String, dynamic>) return null;
    final valute = decoded['Valute'];
    if (valute is! Map<String, dynamic>) return null;

    final rates = <AppCurrency, double>{
      AppCurrency.rub: 1.0,
    };

    for (final currency in AppCurrency.values) {
      if (currency == AppCurrency.rub) continue;
      final entry = valute[currency.code];
      if (entry is Map<String, dynamic>) {
        final nominal = (entry['Nominal'] as num?)?.toDouble() ?? 1.0;
        final value = (entry['Value'] as num?)?.toDouble();
        if (value != null && value > 0 && nominal > 0) {
          rates[currency] = value / nominal;
        }
      }
    }

    if (rates.length < AppCurrency.values.length) {
      // Fill any missing entries with safe baseline values.
      for (final currency in AppCurrency.values) {
        rates.putIfAbsent(currency, () => currency.defaultRubPerUnit);
      }
    }

    return ExchangeRateSnapshot(
      rubPerUnit: rates,
      updatedAt: DateTime.now(),
      source: 'ЦБ РФ (daily_json)',
      isFallback: false,
    );
  }

  /// Parses open.er-api.com (base RUB) feed into RUB-per-1-unit rates.
  static ExchangeRateSnapshot? parseErApiJson(String rawBody) {
    final decoded = jsonDecode(rawBody);
    if (decoded is! Map<String, dynamic>) return null;
    final map = decoded['rates'];
    if (map is! Map<String, dynamic>) return null;

    final rates = <AppCurrency, double>{
      AppCurrency.rub: 1.0,
    };

    for (final currency in AppCurrency.values) {
      if (currency == AppCurrency.rub) continue;
      final unitsPerRub = (map[currency.code] as num?)?.toDouble();
      if (unitsPerRub != null && unitsPerRub > 0) {
        rates[currency] = 1.0 / unitsPerRub;
      } else {
        rates[currency] = currency.defaultRubPerUnit;
      }
    }

    return ExchangeRateSnapshot(
      rubPerUnit: rates,
      updatedAt: DateTime.now(),
      source: 'open.er-api.com',
      isFallback: false,
    );
  }

  void dispose() {
    _client.close();
  }
}

class CurrencyFetchException implements Exception {
  const CurrencyFetchException(this.message);
  final String message;

  @override
  String toString() => message;
}
