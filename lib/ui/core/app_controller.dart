import 'package:material_ui/material_ui.dart';

import '../../data/repositories/finance_repository.dart';
import '../../domain/calculators/finance_calculator.dart';
import '../../domain/models/app_currency.dart';
import '../../domain/models/app_settings.dart';
import '../../domain/models/expense_item.dart';
import '../../domain/models/finance_transaction.dart';
import '../../domain/models/financial_goal.dart';
import '../../domain/models/tax_regime.dart';

/// Main application state controller (ChangeNotifier ViewModel).
class AppController extends ChangeNotifier {
  AppController({required this._repository});

  final FinanceRepository _repository;

  bool _isLoading = true;
  bool _isRefreshingRates = false;
  String? _statusMessage;
  String? _celebrationMessage;

  List<FinancialGoal> _goals = const [];
  List<ExpenseItem> _expenses = const [];
  List<FinanceTransaction> _transactions = const [];
  AppSettings _settings = const AppSettings();
  ExchangeRateSnapshot _rates = ExchangeRateSnapshot.fallback();
  AppCurrency _activeCurrency = AppCurrency.rub;

  bool get isLoading => _isLoading;
  bool get isRefreshingRates => _isRefreshingRates;
  String? get statusMessage => _statusMessage;
  String? get celebrationMessage => _celebrationMessage;

  List<FinancialGoal> get goals => _goals;
  List<FinancialGoal> get regularGoals =>
      _goals.where((g) => !g.isEmergencyFund).toList();
  FinancialGoal? get emergencyGoal =>
      _goals.where((g) => g.isEmergencyFund).firstOrNull;
  FinancialGoal? get primaryGoal {
    final regular = regularGoals;
    if (regular.isEmpty) return null;
    for (final g in regular) {
      if (g.isPrimary) return g;
    }
    return regular.first;
  }

  List<ExpenseItem> get expenses => _expenses;
  List<ExpenseItem> get recurringExpenses =>
      _expenses.where((e) => e.isRecurring).toList();
  List<ExpenseItem> get oneTimeExpenses =>
      _expenses.where((e) => !e.isRecurring).toList();
  List<ExpenseItem> get unpaidOneTimeExpenses =>
      _expenses.where((e) => !e.isRecurring && !e.isPaid).toList();

  /// Total money allocated from incomes to the "На жизнь / Расходы" bucket this month.
  double get expensesAllocatedThisMonth {
    final now = DateTime.now();
    double total = 0.0;
    for (final tx in _transactions) {
      if (tx.type == TransactionType.income &&
          tx.date.year == now.year &&
          tx.date.month == now.month &&
          tx.allocatedExpenses > 0) {
        total += convertToActive(tx.allocatedExpenses, tx.currency);
      }
    }
    return total;
  }

  /// Total of closed (paid) one-time expenses in the current month.
  double get closedOneTimeThisMonth {
    final now = DateTime.now();
    double total = 0.0;
    for (final exp in oneTimeExpenses) {
      if (!exp.isPaid) continue;
      final d = exp.paidDate ?? exp.date;
      if (d.year == now.year && d.month == now.month) {
        total += convertToActive(exp.amount, exp.currency);
      }
    }
    return total;
  }

  /// Total amount deposited today toward a given goal (in active display currency).
  double savedTodayOnGoal(String goalId) {
    final now = DateTime.now();
    double total = 0.0;
    for (final tx in _transactions) {
      if (tx.goalId != goalId) continue;
      if (tx.date.year != now.year ||
          tx.date.month != now.month ||
          tx.date.day != now.day) {
        continue;
      }
      if (tx.type == TransactionType.goalDeposit ||
          tx.type == TransactionType.emergencyDeposit) {
        total += convertToActive(tx.amount, tx.currency);
      } else if (tx.type == TransactionType.goalWithdrawal) {
        total -= convertToActive(tx.amount, tx.currency);
      }
    }
    return total < 0 ? 0.0 : total;
  }

  List<FinanceTransaction> get transactions => _transactions;
  AppSettings get settings => _settings;
  ExchangeRateSnapshot get rates => _rates;
  AppCurrency get activeCurrency => _activeCurrency;

  FinancialPlanSummary get plan => FinanceCalculator.calculatePlan(
        goals: _goals,
        expenses: _expenses,
        settings: _settings,
        displayCurrency: _activeCurrency,
        rates: _rates,
      );

  double convertToActive(double amount, AppCurrency from) {
    return _rates.convert(amount, from: from, to: _activeCurrency);
  }

  double convertCurrency(
    double amount, {
    required AppCurrency from,
    required AppCurrency to,
  }) {
    return _rates.convert(amount, from: from, to: to);
  }

  String consumeStatusMessage() {
    final msg = _statusMessage ?? '';
    _statusMessage = null;
    return msg;
  }

  String? consumeCelebration() {
    final msg = _celebrationMessage;
    _celebrationMessage = null;
    return msg;
  }

  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();

    final loadedSettings = await _repository.loadSettings();
    final loadedGoals = await _repository.loadGoals();
    final loadedExpenses = await _repository.loadExpenses();
    final loadedTransactions = await _repository.loadTransactions();
    final cachedOrFallbackRates = await _repository.loadRates();

    _settings = loadedSettings;
    _activeCurrency = loadedSettings.primaryCurrency;
    _goals = loadedGoals;
    _expenses = loadedExpenses;
    _transactions = loadedTransactions;
    _rates = cachedOrFallbackRates;
    _isLoading = false;
    notifyListeners();

    // Sync emergency fund recommended target passively if recurring expenses exist.
    await _syncEmergencyTargetIfNeeded();
  }

  Future<void> refreshRates({bool userInitiated = false}) async {
    if (_isRefreshingRates) return;
    _isRefreshingRates = true;
    notifyListeners();

    final updated = await _repository.loadRates(forceRefresh: true);
    _rates = updated;
    _isRefreshingRates = false;
    if (userInitiated) {
      _statusMessage = updated.isFallback
          ? 'Сеть недоступна — оставили сохранённый курс.'
          : 'Курсы валют обновлены (${updated.source}).';
    }
    notifyListeners();
  }

  void setActiveDisplayCurrency(AppCurrency currency) {
    if (_activeCurrency == currency) return;
    _activeCurrency = currency;
    notifyListeners();
  }

  Future<void> setPrimaryCurrency(AppCurrency currency) async {
    _activeCurrency = currency;
    _settings = _settings.copyWith(primaryCurrency: currency);
    await _repository.saveSettings(_settings);
    _statusMessage = 'Основная валюта: ${currency.code} (${currency.nameRu})';
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _settings = _settings.copyWith(themeMode: mode);
    await _repository.saveSettings(_settings);
    notifyListeners();
  }

  Future<void> setTaxRegime(TaxRegime regime, {double? customRate}) async {
    _settings = _settings.copyWith(
      taxRegime: regime,
      customTaxRate: customRate ?? _settings.customTaxRate,
    );
    await _repository.saveSettings(_settings);
    notifyListeners();
  }

  Future<void> setEmergencySettings({
    int? targetMonths,
    int? planMonths,
    bool? includeInPlan,
    bool? useCustomTarget,
  }) async {
    _settings = _settings.copyWith(
      emergencyMonthsTarget: targetMonths ?? _settings.emergencyMonthsTarget,
      emergencyPlanMonths: planMonths ?? _settings.emergencyPlanMonths,
      includeEmergencyInPlan: includeInPlan ?? _settings.includeEmergencyInPlan,
      emergencyUseCustomTarget:
          useCustomTarget ?? _settings.emergencyUseCustomTarget,
    );
    await _repository.saveSettings(_settings);
    await _syncEmergencyTargetIfNeeded();
    notifyListeners();
  }

  /// Updates Заначка (подушка) with either a custom user-defined amount or auto 3–6 mo target.
  Future<void> updateEmergencyGoal({
    required bool useCustomTarget,
    double? customTargetAmount,
    required double savedAmount,
    required AppCurrency currency,
    required int targetMonths,
    required int planMonths,
    required bool includeInPlan,
  }) async {
    final existing = emergencyGoal;
    final now = DateTime.now();

    double recurringInTargetCurrency = 0.0;
    for (final exp in recurringExpenses) {
      recurringInTargetCurrency += _rates.convert(
        exp.amount,
        from: exp.currency,
        to: currency,
      );
    }

    final targetAmount = useCustomTarget
        ? (customTargetAmount != null && customTargetAmount > 0
            ? customTargetAmount
            : (existing?.targetAmount ?? 100000))
        : (recurringInTargetCurrency > 0
            ? recurringInTargetCurrency * targetMonths
            : (existing?.targetAmount ?? 100000));

    final updated = FinancialGoal(
      id: existing?.id ?? 'goal_emergency',
      title: existing?.title ?? 'Заначка',
      targetAmount: targetAmount,
      savedAmount: savedAmount < 0 ? 0 : savedAmount,
      currency: currency,
      deadline: DateTime(now.year, now.month + planMonths.clamp(1, 120), now.day),
      createdAt: existing?.createdAt ?? now,
      isEmergencyFund: true,
      iconKey: GoalIconKey.shield,
      colorValue: 0xFFD99B00,
      note: 'На чёрный день',
    );

    _settings = _settings.copyWith(
      emergencyMonthsTarget: targetMonths,
      emergencyPlanMonths: planMonths,
      includeEmergencyInPlan: includeInPlan,
      emergencyUseCustomTarget: useCustomTarget,
    );
    await _repository.saveSettings(_settings);
    await _repository.saveGoal(updated);
    _goals = await _repository.loadGoals();
    _statusMessage = useCustomTarget
        ? 'Цель подушки обновлена.'
        : 'Подушка настроена на $targetMonths мес. трат.';
    notifyListeners();
  }

  /// Removes Заначка (emergency fund) and resets custom flag.
  Future<void> removeEmergencyFund() async {
    final em = emergencyGoal;
    if (em == null) return;
    await _repository.deleteGoal(em.id);
    _settings = _settings.copyWith(emergencyUseCustomTarget: false);
    await _repository.saveSettings(_settings);
    _goals = await _repository.loadGoals();
    _statusMessage = 'Заначка убрана.';
    notifyListeners();
  }

  Future<void> setAutoSplit({
    required int mainGoalPct,
    required int emergencyPct,
    required int expensesPct,
  }) async {
    final total = mainGoalPct + emergencyPct + expensesPct;
    if (total <= 0) return;
    _settings = _settings.copyWith(
      splitMainGoalPct: mainGoalPct,
      splitEmergencyPct: emergencyPct,
      splitExpensesPct: expensesPct,
    );
    await _repository.saveSettings(_settings);
    _statusMessage = 'Распределение сохранено: $mainGoalPct% / $emergencyPct% / $expensesPct%';
    notifyListeners();
  }

  Future<void> setReminders({
    required bool enabled,
    int? hour,
    int? minute,
  }) async {
    final targetHour = hour ?? _settings.reminderHour;
    final targetMinute = minute ?? _settings.reminderMinute;

    if (enabled) {
      final granted = await _repository.enableDailyReminder(
        hour: targetHour,
        minute: targetMinute,
        body: 'Пара минут спокойного внимания к твоей цели — и ты ещё ближе.',
      );
      _settings = _settings.copyWith(
        remindersEnabled: granted,
        reminderHour: targetHour,
        reminderMinute: targetMinute,
      );
      _statusMessage = granted
          ? 'Напоминание включено на ${targetHour.toString().padLeft(2, '0')}:${targetMinute.toString().padLeft(2, '0')}'
          : 'Разрешите уведомления в настройках телефона, чтобы получать напоминания.';
    } else {
      await _repository.disableDailyReminder();
      _settings = _settings.copyWith(
        remindersEnabled: false,
        reminderHour: targetHour,
        reminderMinute: targetMinute,
      );
      _statusMessage = 'Напоминания отключены.';
    }

    await _repository.saveSettings(_settings);
    notifyListeners();
  }

  // ---- Goal CRUD ----

  Future<void> saveGoal(FinancialGoal goal) async {
    await _repository.saveGoal(goal);
    _goals = await _repository.loadGoals();
    _statusMessage = 'Цель «${goal.title}» сохранена';
    notifyListeners();
  }

  Future<void> setPrimaryGoal(String goalId) async {
    final target = _goals.where((g) => g.id == goalId).firstOrNull;
    if (target == null || target.isEmergencyFund) return;
    await _repository.saveGoal(target.copyWith(isPrimary: true));
    _goals = await _repository.loadGoals();
    _statusMessage = 'Главная цель: «${target.title}»';
    notifyListeners();
  }

  Future<void> enableEmergencyFund({double fallbackTarget = 100000}) async {
    if (emergencyGoal != null) return;
    final now = DateTime.now();
    double monthlyLife = 0;
    for (final exp in recurringExpenses) {
      monthlyLife += convertToActive(exp.amount, exp.currency);
    }
    final target = monthlyLife > 0
        ? monthlyLife * _settings.emergencyMonthsTarget
        : fallbackTarget;
    final em = FinancialGoal(
      id: 'goal_emergency',
      title: 'Заначка',
      targetAmount: target,
      savedAmount: 0,
      currency: _activeCurrency,
      deadline: DateTime(now.year + 1, now.month, now.day),
      createdAt: now,
      isEmergencyFund: true,
      iconKey: GoalIconKey.shield,
      colorValue: 0xFF0A6B4A,
      note: 'На чёрный день',
    );
    await _repository.saveGoal(em);
    _goals = await _repository.loadGoals();
    _statusMessage = 'Заначка включена';
    notifyListeners();
  }

  Future<void> deleteGoal(String goalId) async {
    final target = _goals.where((g) => g.id == goalId).firstOrNull;
    if (target == null || target.isEmergencyFund) return;
    await _repository.deleteGoal(goalId);
    _goals = await _repository.loadGoals();
    // Ensure a primary goal remains if any regular goal exists.
    if (regularGoals.isNotEmpty && !regularGoals.any((g) => g.isPrimary)) {
      await _repository.saveGoal(regularGoals.first.copyWith(isPrimary: true));
      _goals = await _repository.loadGoals();
    }
    _statusMessage = 'Цель «${target.title}» удалена';
    notifyListeners();
  }

  Future<void> depositToGoal({
    required String goalId,
    required double amount,
    required AppCurrency currency,
    String? note,
  }) async {
    if (amount <= 0) return;
    final goal = _goals.where((g) => g.id == goalId).firstOrNull;
    if (goal == null) return;

    final prevPct = (goal.progress * 100).floor();
    final deltaInGoalCurrency = _rates.convert(
      amount,
      from: currency,
      to: goal.currency,
    );
    final updatedGoal = goal.copyWith(
      savedAmount: goal.savedAmount + deltaInGoalCurrency,
    );
    await _repository.saveGoal(updatedGoal);

    final tx = FinanceTransaction(
      id: 'tx_${DateTime.now().microsecondsSinceEpoch}',
      type: goal.isEmergencyFund
          ? TransactionType.emergencyDeposit
          : TransactionType.goalDeposit,
      title: note?.trim().isNotEmpty == true ? note!.trim() : goal.title,
      amount: amount,
      currency: currency,
      date: DateTime.now(),
      goalId: goal.id,
    );
    await _repository.recordTransaction(tx);

    await _incrementStreak();

    _goals = await _repository.loadGoals();
    _transactions = await _repository.loadTransactions();

    final newPct = (updatedGoal.progress * 100).floor();
    for (final milestone in [100, 75, 50, 25, 10]) {
      if (prevPct < milestone && newPct >= milestone) {
        _celebrationMessage = milestone == 100
            ? 'Поздравляем! Цель «${goal.title}» полностью достигнута!'
            : 'Новая маленькая победа: «${goal.title}» уже на $milestone%!';
        break;
      }
    }
    _statusMessage = 'Отложено в «${goal.title}». Ты на верном пути!';
    notifyListeners();
  }

  Future<void> withdrawFromGoal({
    required String goalId,
    required double amount,
    required AppCurrency currency,
    String? note,
  }) async {
    if (amount <= 0) return;
    final goal = _goals.where((g) => g.id == goalId).firstOrNull;
    if (goal == null) return;

    final deltaInGoalCurrency = _rates.convert(
      amount,
      from: currency,
      to: goal.currency,
    );
    final nextSaved = (goal.savedAmount - deltaInGoalCurrency).clamp(0.0, double.infinity);
    await _repository.saveGoal(goal.copyWith(savedAmount: nextSaved));
    await _repository.recordTransaction(
      FinanceTransaction(
        id: 'tx_${DateTime.now().microsecondsSinceEpoch}',
        type: TransactionType.goalWithdrawal,
        title: note?.trim().isNotEmpty == true ? note!.trim() : goal.title,
        amount: amount,
        currency: currency,
        date: DateTime.now(),
        goalId: goal.id,
      ),
    );
    _goals = await _repository.loadGoals();
    _transactions = await _repository.loadTransactions();
    _statusMessage = 'План бережно обновлён — всё под контролем.';
    notifyListeners();
  }

  /// Adds income, optionally closes unpaid one-time expenses from it,
  /// and distributes the amount across Main Goal, Заначка, and На жизнь (Expenses Pool).
  Future<void> addIncomeWithAutoSplit({
    required String title,
    required double amount,
    required AppCurrency currency,
    required bool applyAutoSplit,
    List<String> closeOneTimeExpenseIds = const [],
  }) async {
    if (amount <= 0) return;
    final now = DateTime.now();

    // Calculate total of unpaid one-time expenses the user wants to close right now.
    final toClose = _expenses
        .where((e) =>
            !e.isRecurring &&
            !e.isPaid &&
            closeOneTimeExpenseIds.contains(e.id))
        .toList();
    double closedTotal = 0.0;
    for (final exp in toClose) {
      closedTotal += _rates.convert(exp.amount, from: exp.currency, to: currency);
    }
    final netForSplit = (amount - closedTotal).clamp(0.0, amount);

    final split = FinanceCalculator.splitIncome(
      amount: netForSplit,
      mainGoalPct: _settings.splitMainGoalPct,
      emergencyPct: _settings.splitEmergencyPct,
      expensesPct: _settings.splitExpensesPct,
    );

    final mainPart = applyAutoSplit ? split.mainGoalAmount : 0.0;
    final emergencyPart = applyAutoSplit ? split.emergencyAmount : 0.0;
    final expensesPart = applyAutoSplit ? split.expensesAmount : netForSplit;

    final parts = <String>[];
    if (toClose.isNotEmpty) {
      parts.add('Закрыто разовых: ${toClose.length}');
    }
    if (applyAutoSplit) {
      parts.add(
        '${_settings.splitMainGoalPct}% мечта · ${_settings.splitEmergencyPct}% заначка · ${_settings.splitExpensesPct}% жизнь',
      );
    } else {
      parts.add('Вся сумма на жизнь');
    }

    await _repository.recordTransaction(
      FinanceTransaction(
        id: 'tx_inc_${now.microsecondsSinceEpoch}',
        type: TransactionType.income,
        title: title.trim().isEmpty ? 'Доход' : title.trim(),
        amount: amount,
        currency: currency,
        date: now,
        splitSummary: parts.join(' · '),
        allocatedExpenses: expensesPart,
      ),
    );

    // Mark chosen one-time expenses as paid and log closing entries.
    for (final exp in toClose) {
      await _repository.saveExpense(
        exp.copyWith(isPaid: true, paidDate: now),
      );
      await _repository.recordTransaction(
        FinanceTransaction(
          id: 'tx_close_${now.microsecondsSinceEpoch}_${exp.id}',
          type: TransactionType.expense,
          title: 'Закрыто: ${exp.title}',
          amount: exp.amount,
          currency: exp.currency,
          date: now,
        ),
      );
    }

    final mainGoal = primaryGoal;
    final emergency = emergencyGoal;

    if (mainGoal != null && mainPart > 0) {
      final addMain = _rates.convert(mainPart, from: currency, to: mainGoal.currency);
      await _repository.saveGoal(
        mainGoal.copyWith(savedAmount: mainGoal.savedAmount + addMain),
      );
      await _repository.recordTransaction(
        FinanceTransaction(
          id: 'tx_m_${now.microsecondsSinceEpoch + 1}',
          type: TransactionType.goalDeposit,
          title: 'Из дохода: ${mainGoal.title}',
          amount: mainPart,
          currency: currency,
          date: now,
          goalId: mainGoal.id,
        ),
      );
    }

    if (emergency != null && emergencyPart > 0) {
      final addEm = _rates.convert(emergencyPart, from: currency, to: emergency.currency);
      await _repository.saveGoal(
        emergency.copyWith(savedAmount: emergency.savedAmount + addEm),
      );
      await _repository.recordTransaction(
        FinanceTransaction(
          id: 'tx_e_${now.microsecondsSinceEpoch + 2}',
          type: TransactionType.emergencyDeposit,
          title: 'Из дохода: ${emergency.title}',
          amount: emergencyPart,
          currency: currency,
          date: now,
          goalId: emergency.id,
        ),
      );
    }

    if (mainPart > 0 || emergencyPart > 0) {
      await _incrementStreak();
    }

    _goals = await _repository.loadGoals();
    _expenses = await _repository.loadExpenses();
    _transactions = await _repository.loadTransactions();

    final closedNote =
        toClose.isNotEmpty ? ' Закрыто разовых трат: ${toClose.length}.' : '';
    _statusMessage = applyAutoSplit
        ? 'На жизнь добавлено ${expensesPart.round()} ${currency.symbol}.$closedNote'
        : 'Доход записан.$closedNote';
    notifyListeners();
  }

  // ---- Expense CRUD ----

  Future<void> saveExpense(ExpenseItem item, {bool recordHistory = true}) async {
    final isNew = !_expenses.any((e) => e.id == item.id);
    await _repository.saveExpense(item);
    if (isNew && recordHistory) {
      await _repository.recordTransaction(
        FinanceTransaction(
          id: 'tx_exp_${DateTime.now().microsecondsSinceEpoch}',
          type: TransactionType.expense,
          title: item.title,
          amount: item.amount,
          currency: item.currency,
          date: item.date,
        ),
      );
      _transactions = await _repository.loadTransactions();
    }
    _expenses = await _repository.loadExpenses();
    await _syncEmergencyTargetIfNeeded();
    _statusMessage = isNew
        ? 'Трата добавлена. План обновлён.'
        : 'Трата «${item.title}» сохранена.';
    notifyListeners();
  }

  Future<void> toggleExpensePaid(String id) async {
    final exp = _expenses.where((e) => e.id == id).firstOrNull;
    if (exp == null || exp.isRecurring) return;
    final nextPaid = !exp.isPaid;
    await _repository.saveExpense(
      exp.copyWith(
        isPaid: nextPaid,
        paidDate: nextPaid ? DateTime.now() : null,
        clearPaidDate: !nextPaid,
      ),
    );
    _expenses = await _repository.loadExpenses();
    _statusMessage = nextPaid
        ? '«${exp.title}» отмечена как закрытая.'
        : '«${exp.title}» снова открыта.';
    notifyListeners();
  }

  Future<void> deleteExpense(String id) async {
    await _repository.deleteExpense(id);
    _expenses = await _repository.loadExpenses();
    await _syncEmergencyTargetIfNeeded();
    _statusMessage = 'Трата удалена.';
    notifyListeners();
  }

  Future<void> clearAllData() async {
    await _repository.clearAllUserData();
    _settings = _settings.copyWith(streakCount: 0, clearLastSavingDate: true);
    await _repository.saveSettings(_settings);
    _goals = await _repository.loadGoals();
    _expenses = await _repository.loadExpenses();
    _transactions = await _repository.loadTransactions();
    _statusMessage = 'Все данные удалены.';
    notifyListeners();
  }

  Future<void> _incrementStreak() async {
    final next = FinanceCalculator.nextStreak(
      currentStreak: _settings.streakCount,
      lastSavingDate: _settings.lastSavingDate,
    );
    _settings = _settings.copyWith(
      streakCount: next.streak,
      lastSavingDate: next.date,
    );
    await _repository.saveSettings(_settings);
  }

  Future<void> _syncEmergencyTargetIfNeeded() async {
    if (_settings.emergencyUseCustomTarget) return;
    final emergency = emergencyGoal;
    if (emergency == null) return;
    double recurringInEmergencyCurrency = 0.0;
    for (final exp in recurringExpenses) {
      recurringInEmergencyCurrency += _rates.convert(
        exp.amount,
        from: exp.currency,
        to: emergency.currency,
      );
    }
    if (recurringInEmergencyCurrency <= 0) return;
    final recommended =
        recurringInEmergencyCurrency * _settings.emergencyMonthsTarget;
    if ((emergency.targetAmount - recommended).abs() > 1.0) {
      await _repository.saveGoal(emergency.copyWith(targetAmount: recommended));
      _goals = await _repository.loadGoals();
    }
  }
}
