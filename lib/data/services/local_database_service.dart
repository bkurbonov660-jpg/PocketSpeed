import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../../domain/models/app_currency.dart';
import '../../domain/models/app_settings.dart';
import '../../domain/models/expense_item.dart';
import '../../domain/models/finance_transaction.dart';
import '../../domain/models/financial_goal.dart';
import '../../domain/models/tax_regime.dart';

/// SQLite persistence layer (v2). Starts clean with NO demo data.
class LocalDatabaseService {
  LocalDatabaseService({
    Database? database,
    this._customPath,
  }) : _db = database;

  static const _dbName = 'pocketspeed_finance.db';
  static const _dbVersion = 2;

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
        await _seedBaselineRatesAndSettings(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await _safeAddColumn(
            db,
            'ALTER TABLE expenses ADD COLUMN is_paid INTEGER NOT NULL DEFAULT 0',
          );
          await _safeAddColumn(
            db,
            'ALTER TABLE expenses ADD COLUMN paid_date TEXT',
          );
          await _safeAddColumn(
            db,
            'ALTER TABLE transactions ADD COLUMN allocated_expenses REAL NOT NULL DEFAULT 0',
          );
        }
      },
    );
    return _db!;
  }

  static Future<void> _safeAddColumn(Database db, String sql) async {
    try {
      await db.execute(sql);
    } catch (_) {
      // Column already exists.
    }
  }

  static Future<void> createSchemaForTest(Database db) async {
    await _createSchema(db);
    await _seedBaselineRatesAndSettings(db);
  }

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
        note TEXT NOT NULL DEFAULT '',
        is_paid INTEGER NOT NULL DEFAULT 0,
        paid_date TEXT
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
        split_summary TEXT NOT NULL DEFAULT '',
        allocated_expenses REAL NOT NULL DEFAULT 0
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

  /// Seeds only offline currency rates and clean default settings (zero demo data).
  static Future<void> _seedBaselineRatesAndSettings(Database db) async {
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
    await _writeSettings(db, const AppSettings());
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
      orderBy: 'is_recurring DESC, is_paid ASC, date DESC',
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

  Future<List<FinanceTransaction>> getTransactions({int limit = 200}) async {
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
      emergencyUseCustomTarget:
          (map['emergency_use_custom_target'] ?? '0') == '1',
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
      'emergency_use_custom_target':
          settings.emergencyUseCustomTarget ? '1' : '0',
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

  // ---- Reset ----

  Future<void> clearAllUserData() async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('goals');
      await txn.delete('expenses');
      await txn.delete('transactions');
    });
  }

  Future<void> close() async {
    final db = _db;
    if (db != null && db.isOpen) {
      await db.close();
      _db = null;
    }
  }
}
