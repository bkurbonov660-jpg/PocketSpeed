import '../../domain/models/app_currency.dart';
import '../../domain/models/app_settings.dart';
import '../../domain/models/expense_item.dart';
import '../../domain/models/finance_transaction.dart';
import '../../domain/models/financial_goal.dart';
import '../services/currency_api_service.dart';
import '../services/local_database_service.dart';
import '../services/notification_service.dart';

/// Repository coordinating SQLite persistence, 24h cached currency rates, and notifications.
class FinanceRepository {
  FinanceRepository({
    required LocalDatabaseService databaseService,
    required CurrencyApiService currencyApiService,
    required NotificationService notificationService,
  })  : _db = databaseService,
        _currencyApi = currencyApiService,
        _notifications = notificationService;

  final LocalDatabaseService _db;
  final CurrencyApiService _currencyApi;
  final NotificationService _notifications;

  Future<List<FinancialGoal>> loadGoals() => _db.getGoals();

  Future<void> saveGoal(FinancialGoal goal) => _db.upsertGoal(goal);

  Future<void> deleteGoal(String id) => _db.deleteGoal(id);

  Future<List<ExpenseItem>> loadExpenses() => _db.getExpenses();

  Future<void> saveExpense(ExpenseItem item) => _db.upsertExpense(item);

  Future<void> deleteExpense(String id) => _db.deleteExpense(id);

  Future<List<FinanceTransaction>> loadTransactions() => _db.getTransactions();

  Future<void> recordTransaction(FinanceTransaction tx) =>
      _db.insertTransaction(tx);

  Future<AppSettings> loadSettings() => _db.getSettings();

  Future<void> saveSettings(AppSettings settings) => _db.saveSettings(settings);

  Future<ExchangeRateSnapshot> loadRates({bool forceRefresh = false}) async {
    final cached = await _db.getCachedRates();
    if (!forceRefresh && cached != null && !cached.isStale && !cached.isFallback) {
      return cached;
    }

    try {
      final fresh = await _currencyApi.fetchLatestRates();
      await _db.saveRates(fresh);
      return fresh;
    } catch (_) {
      return cached ?? ExchangeRateSnapshot.fallback();
    }
  }

  Future<bool> enableDailyReminder({
    required int hour,
    required int minute,
    required String body,
  }) async {
    final granted = await _notifications.requestPermissions();
    if (granted) {
      await _notifications.scheduleDailyReminder(
        hour: hour,
        minute: minute,
        body: body,
      );
    }
    return granted;
  }

  Future<void> disableDailyReminder() => _notifications.cancelDailyReminder();

  Future<void> clearAllUserData() => _db.clearAllUserData();

  Future<void> restoreDemoData() => _db.restoreDemoData();
}
