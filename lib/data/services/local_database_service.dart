import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../../domain/models/app_currency.dart';
import '../../domain/models/app_settings.dart';
import '../../domain/models/expense_item.dart';
import '../../domain/models/finance_transaction.dart';
import '../../domain/models/financial_goal.dart';
import '../../domain/models/tax_regime.dart';

/// SQLite persistence layer for goals, expenses, transactions, rates, and settings.
class LocalDatabaseService {
  LocalDatabaseService({
    Database? database,
    this._customPath,
  }) : _db = database;

  static const _dbName = 'pocketspeed_finance.db';
  static const _dbVersion = 1;

  Database? _db;
  final String? _customPath;

  Future<Database> get database async {
    final existing = _db;
    if (existing != null && existing.isOpen) return existing;

    final path = _customPath ?? p.join(await getDatabasesPath(), _dbName);
    _db = await openDatabase(
      path,
      version: _dbVersion,
      onCreate: (db, version) async {
        await _createSchema(db);
        await _seedInitialData(db);
      },
    );
    return _db!;
  }

  static Future<void> createSchemaForTest(Database db) => _createSchema(db);

  static Future<void> seedDemoDataForTest(Database db) => _seedInitialData(db);

  static Future<void> _createSchema(Database db) async {
    await db.execute('''
      CREATE TABLE goals (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        target_amount REAL NOT NULL,
        saved_amount REAL NOT NULL,
        currency_code TEXT NOT NULL,
        deadline TEXT NOT NULL,
        created_at TEXT NOT NULL,
        is_primary INTEGER NOT NULL DEFAULT 0,
        is_emergency INTEGER NOT NULL DEFAULT 0,
        icon_key TEXT NOT NULL,
        color_value INTEGER NOT NULL,
        note TEXT NOT NULL DEFAULT ''
      )
    ''');

    await db.execute('''
      CREATE TABLE expenses (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        amount REAL NOT NULL,
        currency_code TEXT NOT NULL,
        category TEXT NOT NULL,
        is_recurring INTEGER NOT NULL DEFAULT 1,
        date TEXT NOT NULL,
        note TEXT NOT NULL DEFAULT ''
      )
    ''');

    await db.execute('''
      CREATE TABLE transactions (
        id TEXT PRIMARY KEY,
        type TEXT NOT NULL,
        title TEXT NOT NULL,
        amount REAL NOT NULL,
        currency_code TEXT NOT NULL,
        date TEXT NOT NULL,
        goal_id TEXT,
        split_summary TEXT NOT NULL DEFAULT ''
      )
    ''');

    await db.execute('''
      CREATE TABLE exchange_rates (
        currency_code TEXT PRIMARY KEY,
        rub_per_unit REAL NOT NULL,
        updated_at TEXT NOT NULL,
        source TEXT NOT NULL,
        is_fallback INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE app_settings (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )
    ''');
  }

  static Future<void> _seedInitialData(Database db) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final goals = [
      FinancialGoal(
        id: 'goal_apartment',
        title: 'На квартиру',
        targetAmount: 2000000,
        savedAmount: 420000,
        currency: AppCurrency.rub,
        deadline: DateTime(now.year + 1, now.month, now.day),
        createdAt: today.subtract(const Duration(days: 60)),
        isPrimary: true,
        iconKey: GoalIconKey.apartment,
        colorValue: 0xFF0F5E8C,
        note: 'Первый взнос за спокойное своё жильё',
      ),
      FinancialGoal(
        id: 'goal_emergency',
        title: 'На чёрный день',
        targetAmount: 504000,
        savedAmount: 95000,
        currency: AppCurrency.rub,
        deadline: DateTime(now.year + 1, now.month, now.day),
        createdAt: today.subtract(const Duration(days: 60)),
        isEmergencyFund: true,
        iconKey: GoalIconKey.shield,
        colorValue: 0xFF0B7A75,
        note: 'Финансовая подушка на 6 месяцев спокойной жизни',
      ),
      FinancialGoal(
        id: 'goal_education',
        title: 'Обучение и рост',
        targetAmount: 180000,
        savedAmount: 62000,
        currency: AppCurrency.rub,
        deadline: DateTime(now.year, now.month + 6, now.day),
        createdAt: today.subtract(const Duration(days: 30)),
        iconKey: GoalIconKey.education,
        colorValue: 0xFF137A55,
        note: 'Профессиональный курс и оборудование',
      ),
    ];

    for (final goal in goals) {
      await db.insert(
        'goals',
        goal.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }

    final expenses = [
      ExpenseItem(
        id: 'exp_rent',
        title: 'Аренда квартиры',
        amount: 38000,
        currency: AppCurrency.rub,
        category: ExpenseCategory.housing,
        isRecurring: true,
        date: today,
        note: 'Оплата 5-го числа',
      ),
      ExpenseItem(
        id: 'exp_utilities',
        title: 'Коммуналка и интернет',
        amount: 6500,
        currency: AppCurrency.rub,
        category: ExpenseCategory.utilities,
        isRecurring: true,
        date: today,
      ),
      ExpenseItem(
        id: 'exp_food',
        title: 'Продукты домой',
        amount: 22000,
        currency: AppCurrency.rub,
        category: ExpenseCategory.food,
        isRecurring: true,
        date: today,
      ),
      ExpenseItem(
        id: 'exp_transport',
        title: 'Транспорт и проезд',
        amount: 4500,
        currency: AppCurrency.rub,
        category: ExpenseCategory.transport,
        isRecurring: true,
        date: today,
      ),
      ExpenseItem(
        id: 'exp_social',
        title: 'На посиделки и кофе',
        amount: 9000,
        currency: AppCurrency.rub,
        category: ExpenseCategory.social,
        isRecurring: true,
        date: today,
        note: 'Встречи с друзьями без чувства вины',
      ),
      ExpenseItem(
        id: 'exp_subs',
        title: 'Подписки и зал',
        amount: 4000,
        currency: AppCurrency.rub,
        category: ExpenseCategory.subscriptions,
        isRecurring: true,
        date: today,
      ),
      ExpenseItem(
        id: 'exp_gift',
        title: 'Подарок другу',
        amount: 3500,
        currency: AppCurrency.rub,
        category: ExpenseCategory.family,
        isRecurring: false,
        date: today.subtract(const Duration(days: 2)),
      ),
    ];

    for (final exp in expenses) {
      await db.insert(
        'expenses',
        exp.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }

    final txs = [
      FinanceTransaction(
        id: 'tx_1',
        type: TransactionType.income,
        title: 'Аванс за проект',
        amount: 120000,
        currency: AppCurrency.rub,
        date: today.subtract(const Duration(days: 1)),
        splitSummary: '50% цель • 20% резерв • 30% расходы',
      ),
      FinanceTransaction(
        id: 'tx_2',
        type: TransactionType.goalDeposit,
        title: 'На квартиру',
        amount: 60000,
        currency: AppCurrency.rub,
        date: today.subtract(const Duration(days: 1)),
        goalId: 'goal_apartment',
      ),
      FinanceTransaction(
        id: 'tx_3',
        type: TransactionType.emergencyDeposit,
        title: 'На чёрный день',
        amount: 24000,
        currency: AppCurrency.rub,
        date: today.subtract(const Duration(days: 1)),
        goalId: 'goal_emergency',
      ),
      FinanceTransaction(
        id: 'tx_4',
        type: TransactionType.expense,
        title: 'Подарок другу',
        amount: 3500,
        currency: AppCurrency.rub,
        date: today.subtract(const Duration(days: 2)),
      ),
    ];

    for (final tx in txs) {
      await db.insert(
        'transactions',
        tx.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }

    // Seed baseline CBR rates from 2026-12-26 with stale timestamp so live sync runs on first open.
    final fallbackDate = DateTime(2026, 12, 26, 8, 0).toIso8601String();
    for (final currency in AppCurrency.values) {
      await db.insert(
        'exchange_rates',
        {
          'currency_code': currency.code,
          'rub_per_unit': currency.defaultRubPerUnit,
          'updated_at': fallbackDate,
          'source': 'Базовый курс ЦБ РФ',
          'is_fallback': 1,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }

    final defaultSettings = AppSettings(
      streakCount: 5,
      lastSavingDate: today.subtract(const Duration(days: 1)),
    );
    await _writeSettings(db, defaultSettings);
  }

  // ---- Goals ----

  Future<List<FinancialGoal>> getGoals() async {
    final db = await database;
    final rows = await db.query(
      'goals',
      orderBy: 'is_emergency ASC, is_primary DESC, created_at ASC',
    );
    return rows.map(FinancialGoal.fromMap).toList();
  }

  Future<void> upsertGoal(FinancialGoal goal) async {
    final db = await database;
    await db.transaction((txn) async {
      if (goal.isPrimary && !goal.isEmergencyFund) {
        await txn.update('goals', {'is_primary': 0}, where: 'is_emergency = 0');
      }
      await txn.insert(
        'goals',
        goal.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    });
  }

  Future<void> deleteGoal(String id) async {
    final db = await database;
    await db.delete('goals', where: 'id = ?', whereArgs: [id]);
  }

  // ---- Expenses ----

  Future<List<ExpenseItem>> getExpenses() async {
    final db = await database;
    final rows = await db.query(
      'expenses',
      orderBy: 'is_recurring DESC, date DESC',
    );
    return rows.map(ExpenseItem.fromMap).toList();
  }

  Future<void> upsertExpense(ExpenseItem item) async {
    final db = await database;
    await db.insert(
      'expenses',
      item.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteExpense(String id) async {
    final db = await database;
    await db.delete('expenses', where: 'id = ?', whereArgs: [id]);
  }

  // ---- Transactions ----

  Future<List<FinanceTransaction>> getTransactions({int limit = 100}) async {
    final db = await database;
    final rows = await db.query(
      'transactions',
      orderBy: 'date DESC',
      limit: limit,
    );
    return rows.map(FinanceTransaction.fromMap).toList();
  }

  Future<void> insertTransaction(FinanceTransaction tx) async {
    final db = await database;
    await db.insert(
      'transactions',
      tx.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // ---- Exchange rates ----

  Future<ExchangeRateSnapshot?> getCachedRates() async {
    final db = await database;
    final rows = await db.query('exchange_rates');
    if (rows.isEmpty) return null;

    final map = <AppCurrency, double>{};
    DateTime? updatedAt;
    String source = 'Кэш';
    bool isFallback = false;

    for (final row in rows) {
      final code = row['currency_code'] as String?;
      final currency = AppCurrency.fromCode(code);
      map[currency] = (row['rub_per_unit'] as num).toDouble();
      updatedAt ??= DateTime.tryParse(row['updated_at'] as String? ?? '');
      source = (row['source'] as String?) ?? source;
      isFallback = (row['is_fallback'] as int? ?? 0) == 1;
    }

    for (final c in AppCurrency.values) {
      map.putIfAbsent(c, () => c.defaultRubPerUnit);
    }

    return ExchangeRateSnapshot(
      rubPerUnit: map,
      updatedAt: updatedAt ?? DateTime.now(),
      source: source,
      isFallback: isFallback,
    );
  }

  Future<void> saveRates(ExchangeRateSnapshot snapshot) async {
    final db = await database;
    final iso = snapshot.updatedAt.toIso8601String();
    await db.transaction((txn) async {
      for (final currency in AppCurrency.values) {
        await txn.insert(
          'exchange_rates',
          {
            'currency_code': currency.code,
            'rub_per_unit': snapshot.rateFor(currency),
            'updated_at': iso,
            'source': snapshot.source,
            'is_fallback': snapshot.isFallback ? 1 : 0,
          },
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    });
  }

  // ---- Settings ----

  Future<AppSettings> getSettings() async {
    final db = await database;
    final rows = await db.query('app_settings');
    final map = <String, String>{
      for (final row in rows) row['key'] as String: row['value'] as String,
    };

    ThemeMode themeMode = ThemeMode.system;
    switch (map['theme_mode']) {
      case 'light':
        themeMode = ThemeMode.light;
      case 'dark':
        themeMode = ThemeMode.dark;
      default:
        themeMode = ThemeMode.system;
    }

    return AppSettings(
      primaryCurrency: AppCurrency.fromCode(map['primary_currency']),
      taxRegime: TaxRegime.fromId(map['tax_regime']),
      customTaxRate: double.tryParse(map['custom_tax_rate'] ?? '') ?? 0.10,
      emergencyMonthsTarget:
          int.tryParse(map['emergency_months_target'] ?? '') ?? 6,
      emergencyPlanMonths:
          int.tryParse(map['emergency_plan_months'] ?? '') ?? 12,
      includeEmergencyInPlan: (map['include_emergency_in_plan'] ?? '1') == '1',
      splitMainGoalPct: int.tryParse(map['split_main_pct'] ?? '') ?? 50,
      splitEmergencyPct: int.tryParse(map['split_emergency_pct'] ?? '') ?? 20,
      splitExpensesPct: int.tryParse(map['split_expenses_pct'] ?? '') ?? 30,
      themeMode: themeMode,
      remindersEnabled: (map['reminders_enabled'] ?? '0') == '1',
      reminderHour: int.tryParse(map['reminder_hour'] ?? '') ?? 20,
      reminderMinute: int.tryParse(map['reminder_minute'] ?? '') ?? 0,
      streakCount: int.tryParse(map['streak_count'] ?? '') ?? 0,
      lastSavingDate: map['last_saving_date']?.isNotEmpty == true
          ? DateTime.tryParse(map['last_saving_date']!)
          : null,
      userName: map['user_name'] ?? '',
    );
  }

  Future<void> saveSettings(AppSettings settings) async {
    final db = await database;
    await _writeSettings(db, settings);
  }

  static Future<void> _writeSettings(Database db, AppSettings settings) async {
    final entries = <String, String>{
      'primary_currency': settings.primaryCurrency.code,
      'tax_regime': settings.taxRegime.id,
      'custom_tax_rate': settings.customTaxRate.toString(),
      'emergency_months_target': settings.emergencyMonthsTarget.toString(),
      'emergency_plan_months': settings.emergencyPlanMonths.toString(),
      'include_emergency_in_plan': settings.includeEmergencyInPlan ? '1' : '0',
      'split_main_pct': settings.splitMainGoalPct.toString(),
      'split_emergency_pct': settings.splitEmergencyPct.toString(),
      'split_expenses_pct': settings.splitExpensesPct.toString(),
      'theme_mode': switch (settings.themeMode) {
        ThemeMode.light => 'light',
        ThemeMode.dark => 'dark',
        ThemeMode.system => 'system',
      },
      'reminders_enabled': settings.remindersEnabled ? '1' : '0',
      'reminder_hour': settings.reminderHour.toString(),
      'reminder_minute': settings.reminderMinute.toString(),
      'streak_count': settings.streakCount.toString(),
      'last_saving_date': settings.lastSavingDate?.toIso8601String() ?? '',
      'user_name': settings.userName,
    };

    await db.transaction((txn) async {
      for (final entry in entries.entries) {
        await txn.insert(
          'app_settings',
          {'key': entry.key, 'value': entry.value},
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    });
  }

  // ---- Reset / Seed ----

  Future<void> clearAllUserData() async {
    final db = await database;
    final now = DateTime.now();
    await db.transaction((txn) async {
      await txn.delete('goals');
      await txn.delete('expenses');
      await txn.delete('transactions');
      await txn.insert('goals', FinancialGoal(
        id: 'goal_emergency',
        title: 'На чёрный день',
        targetAmount: 150000,
        savedAmount: 0,
        currency: AppCurrency.rub,
        deadline: DateTime(now.year + 1, now.month, now.day),
        createdAt: now,
        isEmergencyFund: true,
        iconKey: GoalIconKey.shield,
        colorValue: 0xFF0B7A75,
        note: 'Финансовая подушка безопасности',
      ).toMap());
    });
  }

  Future<void> restoreDemoData() async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('goals');
      await txn.delete('expenses');
      await txn.delete('transactions');
    });
    await _seedInitialData(db);
  }

  Future<void> close() async {
    final db = _db;
    if (db != null && db.isOpen) {
      await db.close();
      _db = null;
    }
  }
}
