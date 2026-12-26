import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:pocketspeed/data/services/currency_api_service.dart';
import 'package:pocketspeed/domain/calculators/finance_calculator.dart';
import 'package:pocketspeed/domain/models/app_currency.dart';
import 'package:pocketspeed/domain/models/app_settings.dart';
import 'package:pocketspeed/domain/models/expense_item.dart';
import 'package:pocketspeed/domain/models/financial_goal.dart';
import 'package:pocketspeed/domain/models/tax_regime.dart';

void main() {
  group('FinanceCalculator tax & income formulas', () {
    test('calculates required gross income accurately for НДФЛ 13%, НПД 6%, 0%', () {
      const net = 100000.0;
      expect(
        FinanceCalculator.requiredGrossIncome(
          netMonthlyNeeded: net,
          taxRate: TaxRegime.ndfl13.effectiveRate(0.1),
        ),
        closeTo(100000 / 0.87, 0.01),
      );
      expect(
        FinanceCalculator.requiredGrossIncome(
          netMonthlyNeeded: net,
          taxRate: TaxRegime.npd6.effectiveRate(0.1),
        ),
        closeTo(100000 / 0.94, 0.01),
      );
      expect(
        FinanceCalculator.requiredGrossIncome(
          netMonthlyNeeded: net,
          taxRate: TaxRegime.none.effectiveRate(0.1),
        ),
        closeTo(100000, 0.01),
      );
      expect(
        FinanceCalculator.requiredGrossIncome(
          netMonthlyNeeded: net,
          taxRate: TaxRegime.custom.effectiveRate(0.20),
        ),
        closeTo(125000, 0.01),
      );
    });

    test('computes full plan with goals, recurring expenses, and emergency fund impact', () {
      final now = DateTime(2026, 12, 26);
      final goals = [
        FinancialGoal(
          id: 'g1',
          title: 'На квартиру',
          targetAmount: 2000000,
          savedAmount: 800000,
          currency: AppCurrency.rub,
          deadline: DateTime(2027, 12, 26),
          createdAt: now,
          isPrimary: true,
        ),
        FinancialGoal(
          id: 'em',
          title: 'На чёрный день',
          targetAmount: 300000,
          savedAmount: 60000,
          currency: AppCurrency.rub,
          deadline: DateTime(2027, 12, 26),
          createdAt: now,
          isEmergencyFund: true,
        ),
      ];
      final expenses = [
        ExpenseItem(
          id: 'e1',
          title: 'Аренда',
          amount: 50000,
          currency: AppCurrency.rub,
          category: ExpenseCategory.housing,
          isRecurring: true,
          date: now,
        ),
      ];
      const settings = AppSettings(
        taxRegime: TaxRegime.ndfl13,
        emergencyMonthsTarget: 6,
        emergencyPlanMonths: 12,
        includeEmergencyInPlan: true,
      );

      final plan = FinanceCalculator.calculatePlan(
        goals: goals,
        expenses: expenses,
        settings: settings,
        displayCurrency: AppCurrency.rub,
        rates: ExchangeRateSnapshot.fallback(),
        now: now,
      );

      expect(plan.emergencyRecommendedTotal, closeTo(300000, 0.1));
      expect(plan.emergencyRemaining, closeTo(240000, 0.1));
      expect(plan.emergencyMonthlySuggested, closeTo(20000, 0.1));
      expect(plan.primaryGoalsMonthlyNet, closeTo(100000, 500));
      expect(plan.totalNetNeededMonthly, closeTo(170000, 500));
      expect(
        plan.totalGrossNeededMonthly,
        closeTo(plan.totalNetNeededMonthly / 0.87, 0.1),
      );
      expect(plan.totalGrossNeededMonthly, greaterThan(plan.totalGrossNeededMonthlyWithoutEmergency));
      expect(plan.emergencyDelayDaysOnPrimary, greaterThan(0));
    });

    test('splits income accurately with default 50/20/30 rule', () {
      final split = FinanceCalculator.splitIncome(
        amount: 100000,
        mainGoalPct: 50,
        emergencyPct: 20,
        expensesPct: 30,
      );
      expect(split.mainGoalAmount, closeTo(50000, 0.01));
      expect(split.emergencyAmount, closeTo(20000, 0.01));
      expect(split.expensesAmount, closeTo(30000, 0.01));
    });

    test('advances streak properly across days', () {
      final day1 = FinanceCalculator.nextStreak(
        currentStreak: 0,
        lastSavingDate: null,
        now: DateTime(2026, 12, 20),
      );
      expect(day1.streak, 1);

      final sameDay = FinanceCalculator.nextStreak(
        currentStreak: 1,
        lastSavingDate: DateTime(2026, 12, 20),
        now: DateTime(2026, 12, 20, 22),
      );
      expect(sameDay.streak, 1);

      final nextDay = FinanceCalculator.nextStreak(
        currentStreak: 1,
        lastSavingDate: DateTime(2026, 12, 20),
        now: DateTime(2026, 12, 21),
      );
      expect(nextDay.streak, 2);

      final skipped = FinanceCalculator.nextStreak(
        currentStreak: 5,
        lastSavingDate: DateTime(2026, 12, 21),
        now: DateTime(2026, 12, 25),
      );
      expect(skipped.streak, 1);
    });
  });

  group('Currencies & API parsing', () {
    test('supports all 7 required currencies and round-trips conversion accurately', () {
      expect(
        AppCurrency.values.map((c) => c.code).toList(),
        ['RUB', 'TJS', 'UZS', 'KZT', 'USD', 'KRW', 'CNY'],
      );
      final rates = ExchangeRateSnapshot.fallback();
      for (final target in AppCurrency.values) {
        final converted = rates.convert(10000, from: AppCurrency.rub, to: target);
        final back = rates.convert(converted, from: target, to: AppCurrency.rub);
        expect(back, closeTo(10000, 0.01));
      }
    });

    test('parses CBR daily JSON feed including nominals', () {
      final body = jsonEncode({
        'Valute': {
          'USD': {'Nominal': 1, 'Value': 82.0},
          'TJS': {'Nominal': 10, 'Value': 89.0},
          'UZS': {'Nominal': 10000, 'Value': 67.0},
          'KZT': {'Nominal': 100, 'Value': 18.0},
          'KRW': {'Nominal': 1000, 'Value': 61.0},
          'CNY': {'Nominal': 1, 'Value': 12.2},
        },
      });
      final parsed = CurrencyApiService.parseCbrJson(body)!;
      expect(parsed.rateFor(AppCurrency.usd), closeTo(82.0, 0.001));
      expect(parsed.rateFor(AppCurrency.tjs), closeTo(8.9, 0.001));
      expect(parsed.rateFor(AppCurrency.uzs), closeTo(0.0067, 0.00001));
      expect(parsed.rateFor(AppCurrency.kzt), closeTo(0.18, 0.0001));
      expect(parsed.rateFor(AppCurrency.krw), closeTo(0.061, 0.0001));
      expect(parsed.rateFor(AppCurrency.cny), closeTo(12.2, 0.001));
    });

    test('parses open.er-api.com feed into RUB-per-unit rates', () {
      final body = jsonEncode({
        'rates': {
          'USD': 0.0125,
          'TJS': 0.11,
          'UZS': 150.0,
          'KZT': 5.5,
          'KRW': 16.0,
          'CNY': 0.08,
        },
      });
      final parsed = CurrencyApiService.parseErApiJson(body)!;
      expect(parsed.rateFor(AppCurrency.usd), closeTo(80.0, 0.001));
      expect(parsed.rateFor(AppCurrency.cny), closeTo(12.5, 0.001));
    });
  });
}
