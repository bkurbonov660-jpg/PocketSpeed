import 'package:material_ui/material_ui.dart';

import 'app_currency.dart';
import 'tax_regime.dart';

/// User-configurable application preferences stored locally in SQLite.
class AppSettings {
  const AppSettings({
    this.primaryCurrency = AppCurrency.rub,
    this.taxRegime = TaxRegime.ndfl13,
    this.customTaxRate = 0.10,
    this.emergencyMonthsTarget = 6,
    this.emergencyPlanMonths = 12,
    this.includeEmergencyInPlan = true,
    this.emergencyUseCustomTarget = false,
    this.splitMainGoalPct = 50,
    this.splitEmergencyPct = 20,
    this.splitExpensesPct = 30,
    this.themeMode = ThemeMode.system,
    this.remindersEnabled = false,
    this.reminderHour = 20,
    this.reminderMinute = 0,
    this.streakCount = 0,
    this.lastSavingDate,
    this.userName = '',
  });

  final AppCurrency primaryCurrency;
  final TaxRegime taxRegime;
  final double customTaxRate;
  final int emergencyMonthsTarget;
  final int emergencyPlanMonths;
  final bool includeEmergencyInPlan;
  final bool emergencyUseCustomTarget;
  final int splitMainGoalPct;
  final int splitEmergencyPct;
  final int splitExpensesPct;
  final ThemeMode themeMode;
  final bool remindersEnabled;
  final int reminderHour;
  final int reminderMinute;
  final int streakCount;
  final DateTime? lastSavingDate;
  final String userName;

  double get effectiveTaxRate => taxRegime.effectiveRate(customTaxRate);

  int get splitSum => splitMainGoalPct + splitEmergencyPct + splitExpensesPct;

  AppSettings copyWith({
    AppCurrency? primaryCurrency,
    TaxRegime? taxRegime,
    double? customTaxRate,
    int? emergencyMonthsTarget,
    int? emergencyPlanMonths,
    bool? includeEmergencyInPlan,
    bool? emergencyUseCustomTarget,
    int? splitMainGoalPct,
    int? splitEmergencyPct,
    int? splitExpensesPct,
    ThemeMode? themeMode,
    bool? remindersEnabled,
    int? reminderHour,
    int? reminderMinute,
    int? streakCount,
    DateTime? lastSavingDate,
    bool clearLastSavingDate = false,
    String? userName,
  }) {
    return AppSettings(
      primaryCurrency: primaryCurrency ?? this.primaryCurrency,
      taxRegime: taxRegime ?? this.taxRegime,
      customTaxRate: customTaxRate ?? this.customTaxRate,
      emergencyMonthsTarget: emergencyMonthsTarget ?? this.emergencyMonthsTarget,
      emergencyPlanMonths: emergencyPlanMonths ?? this.emergencyPlanMonths,
      includeEmergencyInPlan:
          includeEmergencyInPlan ?? this.includeEmergencyInPlan,
      emergencyUseCustomTarget:
          emergencyUseCustomTarget ?? this.emergencyUseCustomTarget,
      splitMainGoalPct: splitMainGoalPct ?? this.splitMainGoalPct,
      splitEmergencyPct: splitEmergencyPct ?? this.splitEmergencyPct,
      splitExpensesPct: splitExpensesPct ?? this.splitExpensesPct,
      themeMode: themeMode ?? this.themeMode,
      remindersEnabled: remindersEnabled ?? this.remindersEnabled,
      reminderHour: reminderHour ?? this.reminderHour,
      reminderMinute: reminderMinute ?? this.reminderMinute,
      streakCount: streakCount ?? this.streakCount,
      lastSavingDate:
          clearLastSavingDate ? null : (lastSavingDate ?? this.lastSavingDate),
      userName: userName ?? this.userName,
    );
  }
}
