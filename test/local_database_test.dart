import 'package:flutter_test/flutter_test.dart';
import 'package:pocketspeed/data/services/local_database_service.dart';
import 'package:pocketspeed/domain/models/app_currency.dart';
import 'package:pocketspeed/domain/models/expense_item.dart';
import 'package:pocketspeed/domain/models/finance_transaction.dart';
import 'package:pocketspeed/domain/models/financial_goal.dart';
import 'package:pocketspeed/domain/models/tax_regime.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  test('SQLite v2 starts clean with no demo data and persists paid/pool fields',
      () async {
    final db = await openDatabase(
      inMemoryDatabasePath,
      version: 2,
      onCreate: (db, version) async {
        await LocalDatabaseService.createSchemaForTest(db);
      },
    );

    final service = LocalDatabaseService(database: db);

    // Zero demo data on fresh install!
    expect(await service.getGoals(), isEmpty);
    expect(await service.getExpenses(), isEmpty);
    expect(await service.getTransactions(), isEmpty);

    // Insert & verify goal CRUD.
    final goal = FinancialGoal(
      id: 'goal_trip',
      title: 'Поездка',
      targetAmount: 12000,
      savedAmount: 2000,
      currency: AppCurrency.tjs,
      deadline: DateTime(2027, 8, 1),
      createdAt: DateTime(2026, 12, 26),
      isPrimary: true,
    );
    await service.upsertGoal(goal);
    expect((await service.getGoals()).single.id, 'goal_trip');

    // Insert unpaid one-time expense then mark paid.
    final paidTime = DateTime(2026, 12, 26, 14, 0);
    await service.upsertExpense(
      ExpenseItem(
        id: 'exp_once',
        title: 'Подарок',
        amount: 3500,
        currency: AppCurrency.rub,
        category: ExpenseCategory.family,
        isRecurring: false,
        date: DateTime(2026, 12, 26),
      ),
    );
    final loadedExp = (await service.getExpenses()).single;
    expect(loadedExp.isPaid, isFalse);

    await service.upsertExpense(
      loadedExp.copyWith(isPaid: true, paidDate: paidTime),
    );
    final closedExp = (await service.getExpenses()).single;
    expect(closedExp.isPaid, isTrue);
    expect(closedExp.paidDate, paidTime);

    // Insert income transaction with exact allocatedExpenses value.
    await service.insertTransaction(
      FinanceTransaction(
        id: 'tx_inc_1',
        type: TransactionType.income,
        title: 'Зарплата',
        amount: 100000,
        currency: AppCurrency.rub,
        date: DateTime(2026, 12, 26),
        allocatedExpenses: 30000,
      ),
    );
    expect((await service.getTransactions()).single.allocatedExpenses, 30000);

    // Settings persist cleanly.
    final settings = await service.getSettings();
    await service.saveSettings(
      settings.copyWith(
        primaryCurrency: AppCurrency.tjs,
        taxRegime: TaxRegime.npd6,
        splitMainGoalPct: 60,
        emergencyUseCustomTarget: true,
      ),
    );
    final reloaded = await service.getSettings();
    expect(reloaded.primaryCurrency, AppCurrency.tjs);
    expect(reloaded.taxRegime, TaxRegime.npd6);
    expect(reloaded.splitMainGoalPct, 60);
    expect(reloaded.emergencyUseCustomTarget, isTrue);

    await service.clearAllUserData();
    expect(await service.getExpenses(), isEmpty);
    expect(await service.getGoals(), isEmpty);
    expect(await service.getTransactions(), isEmpty);

    await service.close();
  });
}
