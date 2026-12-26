import 'package:flutter_test/flutter_test.dart';
import 'package:pocketspeed/data/services/local_database_service.dart';
import 'package:pocketspeed/domain/models/app_currency.dart';
import 'package:pocketspeed/domain/models/expense_item.dart';
import 'package:pocketspeed/domain/models/financial_goal.dart';
import 'package:pocketspeed/domain/models/tax_regime.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  test('SQLite schema seeds demo data and persists CRUD changes', () async {
    final db = await openDatabase(
      inMemoryDatabasePath,
      version: 1,
      onCreate: (db, version) async {
        await LocalDatabaseService.createSchemaForTest(db);
        await LocalDatabaseService.seedDemoDataForTest(db);
      },
    );

    final service = LocalDatabaseService(database: db);

    final goals = await service.getGoals();
    expect(goals.length, 3);
    expect(goals.any((g) => g.isPrimary && g.title == 'На квартиру'), isTrue);
    expect(goals.any((g) => g.isEmergencyFund), isTrue);

    final expenses = await service.getExpenses();
    expect(expenses.length, 7);

    final newGoal = FinancialGoal(
      id: 'goal_trip',
      title: 'Поездка в горы',
      targetAmount: 12000,
      savedAmount: 2000,
      currency: AppCurrency.tjs,
      deadline: DateTime(2027, 8, 1),
      createdAt: DateTime(2026, 12, 26),
      isPrimary: true,
    );
    await service.upsertGoal(newGoal);
    final updatedGoals = await service.getGoals();
    expect(updatedGoals.where((g) => g.isPrimary).single.id, 'goal_trip');

    await service.upsertExpense(
      ExpenseItem(
        id: 'exp_tea',
        title: 'Чай с друзьями',
        amount: 250,
        currency: AppCurrency.tjs,
        category: ExpenseCategory.social,
        isRecurring: false,
        date: DateTime(2026, 12, 26),
      ),
    );
    expect((await service.getExpenses()).length, 8);

    final settings = await service.getSettings();
    await service.saveSettings(
      settings.copyWith(
        primaryCurrency: AppCurrency.tjs,
        taxRegime: TaxRegime.npd6,
        splitMainGoalPct: 60,
        splitEmergencyPct: 20,
        splitExpensesPct: 20,
      ),
    );
    final reloadedSettings = await service.getSettings();
    expect(reloadedSettings.primaryCurrency, AppCurrency.tjs);
    expect(reloadedSettings.taxRegime, TaxRegime.npd6);
    expect(reloadedSettings.splitMainGoalPct, 60);

    await service.clearAllUserData();
    expect((await service.getExpenses()), isEmpty);
    expect((await service.getGoals()).single.isEmergencyFund, isTrue);

    await service.restoreDemoData();
    expect((await service.getGoals()).length, 3);

    await service.close();
  });
}
