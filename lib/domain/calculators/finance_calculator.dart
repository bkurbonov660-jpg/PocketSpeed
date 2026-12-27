import 'dart:math' as math;

import '../models/app_currency.dart';
import '../models/app_settings.dart';
import '../models/expense_item.dart';
import '../models/financial_goal.dart';

/// Calculated monthly/weekly/daily income plan expressed in a chosen currency.
class FinancialPlanSummary {
  const FinancialPlanSummary({
    required this.displayCurrency,
    required this.primaryGoalsMonthlyNet,
    required this.otherGoalsMonthlyNet,
    required this.emergencyRecommendedTotal,
    required this.emergencySaved,
    required this.emergencyRemaining,
    required this.emergencyMonthlySuggested,
    required this.emergencyIncludedMonthly,
    required this.recurringExpensesMonthly,
    required this.oneTimeExpensesThisMonth,
    required this.totalNetNeededMonthly,
    required this.totalGrossNeededMonthly,
    required this.totalGrossNeededMonthlyWithoutEmergency,
    required this.taxAmountMonthly,
    required this.taxRate,
    required this.emergencyDelayDaysOnPrimary,
    required this.primaryGoalRequiredMonthly,
    required this.primaryGoalRequiredWeekly,
    required this.primaryGoalRequiredDaily,
    required this.overallGoalProgress,
    required this.totalSavedInGoals,
    required this.totalTargetInGoals,
  });

  final AppCurrency displayCurrency;
  final double primaryGoalsMonthlyNet;
  final double otherGoalsMonthlyNet;
  final double emergencyRecommendedTotal;
  final double emergencySaved;
  final double emergencyRemaining;
  final double emergencyMonthlySuggested;
  final double emergencyIncludedMonthly;
  final double recurringExpensesMonthly;
  final double oneTimeExpensesThisMonth;
  final double totalNetNeededMonthly;
  final double totalGrossNeededMonthly;
  final double totalGrossNeededMonthlyWithoutEmergency;
  final double taxAmountMonthly;
  final double taxRate;
  final int emergencyDelayDaysOnPrimary;
  final double primaryGoalRequiredMonthly;
  final double primaryGoalRequiredWeekly;
  final double primaryGoalRequiredDaily;
  final double overallGoalProgress;
  final double totalSavedInGoals;
  final double totalTargetInGoals;

  double get goalsMonthlyTotal => primaryGoalsMonthlyNet + otherGoalsMonthlyNet;

  double get totalGrossNeededWeekly => totalGrossNeededMonthly / 4.345;
  double get totalGrossNeededDaily => totalGrossNeededMonthly / 30.4375;

  double get totalNetNeededWeekly => totalNetNeededMonthly / 4.345;
  double get totalNetNeededDaily => totalNetNeededMonthly / 30.4375;

  double get emergencyProgress => emergencyRecommendedTotal <= 0
      ? 0.0
      : (emergencySaved / emergencyRecommendedTotal).clamp(0.0, 1.0);

  double get emergencyExtraGrossMonthly =>
      math.max(0.0, totalGrossNeededMonthly - totalGrossNeededMonthlyWithoutEmergency);
}

/// Auto-distribution breakdown preview when adding income.
class IncomeSplitBreakdown {
  const IncomeSplitBreakdown({
    required this.totalAmount,
    required this.mainGoalAmount,
    required this.emergencyAmount,
    required this.expensesAmount,
    required this.mainGoalPct,
    required this.emergencyPct,
    required this.expensesPct,
  });

  final double totalAmount;
  final double mainGoalAmount;
  final double emergencyAmount;
  final double expensesAmount;
  final int mainGoalPct;
  final int emergencyPct;
  final int expensesPct;
}

/// Milestone definition for behavioral encouragement.
class GoalMilestone {
  const GoalMilestone({
    required this.percent,
    required this.title,
    required this.reached,
  });

  final int percent;
  final String title;
  final bool reached;
}

/// Pure, side-effect-free financial math engine.
class FinanceCalculator {
  const FinanceCalculator._();

  static const double _daysPerMonth = 30.4375;
  static const double _weeksPerMonth = 4.345;

  /// Core prompt formula:
  /// Required Gross = (Goal/mo + Expenses/mo) / (1 - taxRate)
  static double requiredGrossIncome({
    required double netMonthlyNeeded,
    required double taxRate,
  }) {
    if (netMonthlyNeeded <= 0) return 0.0;
    final safeRate = taxRate.clamp(0.0, 0.85);
    return netMonthlyNeeded / (1.0 - safeRate);
  }

  /// Calculates required net savings per month/week/day for a single goal.
  static ({double monthly, double weekly, double daily}) requiredForGoal(
    FinancialGoal goal, {
    required AppCurrency displayCurrency,
    required ExchangeRateSnapshot rates,
    DateTime? now,
  }) {
    final remaining = rates.convert(
      goal.remainingAmount,
      from: goal.currency,
      to: displayCurrency,
    );
    if (remaining <= 0) {
      return (monthly: 0.0, weekly: 0.0, daily: 0.0);
    }
    final days = math.max(1, goal.daysLeft(from: now));
    final daily = remaining / days;
    final weekly = daily * 7.0;
    final monthly = daily * math.min(_daysPerMonth, days.toDouble());
    // When deadline is less than 1 month away, monthly equals the full remaining amount.
    final normalizedMonthly = days <= 30 ? remaining : (remaining / (days / _daysPerMonth));
    return (
      monthly: math.max(monthly, normalizedMonthly),
      weekly: days < 7 ? remaining : weekly,
      daily: daily,
    );
  }

  /// Splits income according to configured percentages (normalized to sum to 100).
  static IncomeSplitBreakdown splitIncome({
    required double amount,
    required int mainGoalPct,
    required int emergencyPct,
    required int expensesPct,
  }) {
    final safeAmount = math.max(0.0, amount);
    final sum = mainGoalPct + emergencyPct + expensesPct;
    final nMain = sum > 0 ? mainGoalPct / sum : 0.5;
    final nEmergency = sum > 0 ? emergencyPct / sum : 0.2;
    final nExpenses = sum > 0 ? expensesPct / sum : 0.3;

    final mainAmt = safeAmount * nMain;
    final emergencyAmt = safeAmount * nEmergency;
    final expensesAmt = math.max(0.0, safeAmount - mainAmt - emergencyAmt);

    return IncomeSplitBreakdown(
      totalAmount: safeAmount,
      mainGoalAmount: mainAmt,
      emergencyAmount: emergencyAmt,
      expensesAmount: expensesAmt,
      mainGoalPct: (nMain * 100).round(),
      emergencyPct: (nEmergency * 100).round(),
      expensesPct: (nExpenses * 100).round(),
    );
  }

  /// Builds the full cross-currency financial plan summary.
  static FinancialPlanSummary calculatePlan({
    required List<FinancialGoal> goals,
    required List<ExpenseItem> expenses,
    required AppSettings settings,
    required AppCurrency displayCurrency,
    required ExchangeRateSnapshot rates,
    DateTime? now,
  }) {
    final refDate = now ?? DateTime.now();

    double recurringMonthly = 0.0;
    double oneTimeThisMonth = 0.0;
    for (final exp in expenses) {
      final converted = rates.convert(
        exp.amount,
        from: exp.currency,
        to: displayCurrency,
      );
      if (exp.isRecurring) {
        recurringMonthly += converted;
      } else if (exp.date.year == refDate.year && exp.date.month == refDate.month) {
        oneTimeThisMonth += converted;
      }
    }

    final regularGoals = goals.where((g) => !g.isEmergencyFund).toList();
    final emergencyGoal = goals.where((g) => g.isEmergencyFund).firstOrNull;
    final primaryGoal = _selectPrimaryGoal(regularGoals);

    double primaryMonthly = 0.0;
    double primaryWeekly = 0.0;
    double primaryDaily = 0.0;
    double otherGoalsMonthly = 0.0;
    double totalSaved = 0.0;
    double totalTarget = 0.0;

    for (final goal in regularGoals) {
      final savedConv = rates.convert(
        goal.savedAmount,
        from: goal.currency,
        to: displayCurrency,
      );
      final targetConv = rates.convert(
        goal.targetAmount,
        from: goal.currency,
        to: displayCurrency,
      );
      totalSaved += savedConv;
      totalTarget += targetConv;

      final req = requiredForGoal(
        goal,
        displayCurrency: displayCurrency,
        rates: rates,
        now: refDate,
      );
      if (primaryGoal != null && goal.id == primaryGoal.id) {
        primaryMonthly = req.monthly;
        primaryWeekly = req.weekly;
        primaryDaily = req.daily;
      } else {
        otherGoalsMonthly += req.monthly;
      }
    }

    final hasActivePlan = regularGoals.isNotEmpty || recurringMonthly > 0;
    final hasCustomEmergency =
        emergencyGoal != null && settings.emergencyUseCustomTarget;

    // Emergency fund calculation: either custom target chosen by the user,
    // or auto N months of recurring expenses.
    final recommendedEmergency = emergencyGoal == null
        ? (!hasActivePlan ? 0.0 : recurringMonthly * settings.emergencyMonthsTarget)
        : (hasCustomEmergency
            ? rates.convert(
                emergencyGoal.targetAmount,
                from: emergencyGoal.currency,
                to: displayCurrency,
              )
            : (!hasActivePlan
                ? 0.0
                : (recurringMonthly > 0
                    ? recurringMonthly * settings.emergencyMonthsTarget
                    : rates.convert(
                        emergencyGoal.targetAmount,
                        from: emergencyGoal.currency,
                        to: displayCurrency,
                      ))));

    final emergencySaved = emergencyGoal != null
        ? rates.convert(
            emergencyGoal.savedAmount,
            from: emergencyGoal.currency,
            to: displayCurrency,
          )
        : 0.0;

    final emergencyRemaining = math.max(0.0, recommendedEmergency - emergencySaved);
    final emergencyMonths = math.max(1, settings.emergencyPlanMonths);
    final emergencySuggestedMonthly =
        ((hasActivePlan || hasCustomEmergency) &&
                emergencyGoal != null &&
                emergencyRemaining > 0)
            ? emergencyRemaining / emergencyMonths
            : 0.0;
    final emergencyIncludedMonthly =
        settings.includeEmergencyInPlan ? emergencySuggestedMonthly : 0.0;

    final netWithoutEmergency =
        primaryMonthly + otherGoalsMonthly + recurringMonthly;
    final netWithEmergency = netWithoutEmergency + emergencyIncludedMonthly;

    final taxRate = settings.effectiveTaxRate;
    final grossWithoutEmergency = requiredGrossIncome(
      netMonthlyNeeded: netWithoutEmergency,
      taxRate: taxRate,
    );
    final grossWithEmergency = requiredGrossIncome(
      netMonthlyNeeded: netWithEmergency,
      taxRate: taxRate,
    );

    // Estimate how many days the primary goal shifts if emergency saving is funded
    // from the same monthly savings capacity instead of increasing income.
    int delayDays = 0;
    if (primaryGoal != null &&
        emergencySuggestedMonthly > 0 &&
        primaryMonthly > 0 &&
        !primaryGoal.isCompleted) {
      final remainingPrimary = rates.convert(
        primaryGoal.remainingAmount,
        from: primaryGoal.currency,
        to: displayCurrency,
      );
      final currentDays = math.max(1, primaryGoal.daysLeft(from: refDate));
      final reducedMonthly = math.max(
        primaryMonthly * 0.2,
        primaryMonthly - emergencySuggestedMonthly,
      );
      final slowerDays = (remainingPrimary / (reducedMonthly / _daysPerMonth)).ceil();
      delayDays = math.max(0, slowerDays - currentDays);
    }

    final overallProgress =
        totalTarget > 0 ? (totalSaved / totalTarget).clamp(0.0, 1.0) : 0.0;

    return FinancialPlanSummary(
      displayCurrency: displayCurrency,
      primaryGoalsMonthlyNet: primaryMonthly,
      otherGoalsMonthlyNet: otherGoalsMonthly,
      emergencyRecommendedTotal: recommendedEmergency,
      emergencySaved: emergencySaved,
      emergencyRemaining: emergencyRemaining,
      emergencyMonthlySuggested: emergencySuggestedMonthly,
      emergencyIncludedMonthly: emergencyIncludedMonthly,
      recurringExpensesMonthly: recurringMonthly,
      oneTimeExpensesThisMonth: oneTimeThisMonth,
      totalNetNeededMonthly: netWithEmergency,
      totalGrossNeededMonthly: grossWithEmergency,
      totalGrossNeededMonthlyWithoutEmergency: grossWithoutEmergency,
      taxAmountMonthly: math.max(0.0, grossWithEmergency - netWithEmergency),
      taxRate: taxRate,
      emergencyDelayDaysOnPrimary: delayDays,
      primaryGoalRequiredMonthly: primaryMonthly,
      primaryGoalRequiredWeekly:
          primaryWeekly > 0 ? primaryWeekly : primaryMonthly / _weeksPerMonth,
      primaryGoalRequiredDaily: primaryDaily,
      overallGoalProgress: overallProgress,
      totalSavedInGoals: totalSaved,
      totalTargetInGoals: totalTarget,
    );
  }

  static FinancialGoal? _selectPrimaryGoal(List<FinancialGoal> regularGoals) {
    if (regularGoals.isEmpty) return null;
    for (final goal in regularGoals) {
      if (goal.isPrimary) return goal;
    }
    return regularGoals.first;
  }

  /// Generates supportive, non-guilt behavioral messages grounded in progress.
  static String supportiveMessage({
    required double progress,
    required int streakCount,
    required bool emergencyFunded,
  }) {
    if (progress >= 1.0) {
      return 'Цель достигнута! Это отличная победа — можно выбрать следующую мечту.';
    }
    if (progress >= 0.75) {
      return 'Осталось совсем немного — ты уже на финишной прямой.';
    }
    if (progress >= 0.5) {
      return 'Больше половины пути позади! Спокойный ритм даёт уверенный результат.';
    }
    if (progress >= 0.25) {
      return 'Ты на верном пути — уже пройдена заметная часть дистанции.';
    }
    if (streakCount >= 3) {
      return 'Отличная серия из $streakCount дн.! Регулярные маленькие шаги работают лучше рывков.';
    }
    if (!emergencyFunded) {
      return 'Даже небольшой вклад сегодня укрепляет и цель, и твою финансовую подушку.';
    }
    return 'Ты на верном пути. Любой шаг — даже самый маленький — приближает цель.';
  }

  /// Returns milestone badges for a goal progress value (0..1).
  static List<GoalMilestone> milestonesFor(double progress) {
    final pct = (progress * 100).floor();
    return [
      GoalMilestone(percent: 10, title: 'Старт', reached: pct >= 10),
      GoalMilestone(percent: 25, title: 'Четверть', reached: pct >= 25),
      GoalMilestone(percent: 50, title: 'Половина', reached: pct >= 50),
      GoalMilestone(percent: 75, title: 'Финиш', reached: pct >= 75),
      GoalMilestone(percent: 100, title: 'Победа', reached: pct >= 100),
    ];
  }

  /// Computes updated streak when a saving action happens today.
  static ({int streak, DateTime date}) nextStreak({
    required int currentStreak,
    required DateTime? lastSavingDate,
    DateTime? now,
  }) {
    final ref = now ?? DateTime.now();
    final today = DateTime(ref.year, ref.month, ref.day);
    if (lastSavingDate == null) {
      return (streak: 1, date: today);
    }
    final last = DateTime(
      lastSavingDate.year,
      lastSavingDate.month,
      lastSavingDate.day,
    );
    final diff = today.difference(last).inDays;
    if (diff <= 0) {
      return (streak: math.max(1, currentStreak), date: today);
    }
    if (diff == 1) {
      return (streak: currentStreak + 1, date: today);
    }
    return (streak: 1, date: today);
  }
}
