import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocketspeed/data/repositories/finance_repository.dart';
import 'package:pocketspeed/data/services/currency_api_service.dart';
import 'package:pocketspeed/data/services/local_database_service.dart';
import 'package:pocketspeed/data/services/notification_service.dart';
import 'package:pocketspeed/domain/models/app_currency.dart';
import 'package:pocketspeed/domain/models/app_settings.dart';
import 'package:pocketspeed/domain/models/expense_item.dart';
import 'package:pocketspeed/domain/models/finance_transaction.dart';
import 'package:pocketspeed/domain/models/financial_goal.dart';
import 'package:pocketspeed/main.dart';
import 'package:pocketspeed/ui/core/app_controller.dart';
import 'package:pocketspeed/ui/core/widgets/currency_picker_button.dart';

class _InMemoryRepository extends FinanceRepository {
  _InMemoryRepository()
      : super(
          databaseService: LocalDatabaseService(),
          currencyApiService: CurrencyApiService(),
          notificationService: NotificationService(),
        ) {
    final now = DateTime(2026, 12, 26);
    _goals = [
      FinancialGoal(
        id: 'goal_apartment',
        title: 'На квартиру',
        targetAmount: 2000000,
        savedAmount: 420000,
        currency: AppCurrency.rub,
        deadline: DateTime(2027, 12, 26),
        createdAt: now,
        isPrimary: true,
        iconKey: GoalIconKey.apartment,
      ),
      FinancialGoal(
        id: 'goal_emergency',
        title: 'На чёрный день',
        targetAmount: 504000,
        savedAmount: 95000,
        currency: AppCurrency.rub,
        deadline: DateTime(2027, 12, 26),
        createdAt: now,
        isEmergencyFund: true,
        iconKey: GoalIconKey.shield,
      ),
    ];
    _expenses = [
      ExpenseItem(
        id: 'exp_rent',
        title: 'Аренда квартиры',
        amount: 38000,
        currency: AppCurrency.rub,
        category: ExpenseCategory.housing,
        isRecurring: true,
        date: now,
      ),
      ExpenseItem(
        id: 'exp_social',
        title: 'На посиделки',
        amount: 9000,
        currency: AppCurrency.rub,
        category: ExpenseCategory.social,
        isRecurring: true,
        date: now,
      ),
    ];
    _transactions = [
      FinanceTransaction(
        id: 'tx_1',
        type: TransactionType.income,
        title: 'Аванс',
        amount: 120000,
        currency: AppCurrency.rub,
        date: now,
        splitSummary: '50% цель · 20% резерв · 30% расходы',
      ),
    ];
  }

  late List<FinancialGoal> _goals;
  late List<ExpenseItem> _expenses;
  late List<FinanceTransaction> _transactions;
  AppSettings _settings = const AppSettings(streakCount: 5);

  @override
  Future<List<FinancialGoal>> loadGoals() async => List.of(_goals);

  @override
  Future<void> saveGoal(FinancialGoal goal) async {
    _goals.removeWhere((g) => g.id == goal.id);
    _goals.add(goal);
  }

  @override
  Future<void> deleteGoal(String id) async {
    _goals.removeWhere((g) => g.id == id);
  }

  @override
  Future<List<ExpenseItem>> loadExpenses() async => List.of(_expenses);

  @override
  Future<void> saveExpense(ExpenseItem item) async {
    _expenses.removeWhere((e) => e.id == item.id);
    _expenses.add(item);
  }

  @override
  Future<void> deleteExpense(String id) async {
    _expenses.removeWhere((e) => e.id == id);
  }

  @override
  Future<List<FinanceTransaction>> loadTransactions() async =>
      List.of(_transactions);

  @override
  Future<void> recordTransaction(FinanceTransaction tx) async {
    _transactions.insert(0, tx);
  }

  @override
  Future<AppSettings> loadSettings() async => _settings;

  @override
  Future<void> saveSettings(AppSettings settings) async {
    _settings = settings;
  }

  @override
  Future<ExchangeRateSnapshot> loadRates({bool forceRefresh = false}) async {
    return ExchangeRateSnapshot.fallback();
  }
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('ru_RU');
  });

  testWidgets('Finora v2 classic UI renders cleanly with currency picker, Guide & FAQ',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.6;
    addTearDown(tester.view.reset);

    final controller = AppController(repository: _InMemoryRepository());
    await controller.initialize();

    await tester.pumpWidget(PocketSpeedApp(controller: controller));
    await tester.pumpAndSettle();

    // Home screen classic elements.
    expect(find.text('Finora'), findsOneWidget);
    expect(find.text('На квартиру'), findsOneWidget);
    expect(find.text('Нужно зарабатывать'), findsOneWidget);
    expect(find.text('Подробнее о расчёте'), findsOneWidget);

    // Progressive disclosure: expand calculation breakdown.
    await tester.tap(find.text('Подробнее о расчёте'));
    await tester.pumpAndSettle();
    expect(find.text('На цели (чистыми)'), findsOneWidget);

    // Switch currency via compact CurrencyPickerButton bottom sheet to TJS.
    await tester.tap(find.byType(CurrencyPickerButton).first);
    await tester.pumpAndSettle();
    expect(find.text('Валюта отображения'), findsOneWidget);
    await tester.tap(find.textContaining('TJS ·'));
    await tester.pumpAndSettle();
    expect(controller.activeCurrency, AppCurrency.tjs);

    // Switch to USD as well.
    await tester.tap(find.byType(CurrencyPickerButton).first);
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('USD ·'));
    await tester.pumpAndSettle();
    expect(controller.activeCurrency, AppCurrency.usd);

    // Navigate to Goals and open Emergency Fund settings.
    await tester.tap(find.text('Цели'));
    await tester.pumpAndSettle();
    expect(find.text('На чёрный день'), findsOneWidget);
    await tester.tap(find.text('Настроить'));
    await tester.pumpAndSettle();
    expect(find.text('Учитывать в плане дохода'), findsOneWidget);

    // Navigate to Expenses, toggle tax regime and chart.
    await tester.tap(find.text('Расходы'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('НПД 6%'));
    await tester.pumpAndSettle();
    expect(controller.settings.effectiveTaxRate, closeTo(0.06, 0.0001));
    await tester.tap(find.text('Диаграмма'));
    await tester.pumpAndSettle();
    expect(find.text('Скрыть график'), findsOneWidget);

    // Navigate to Settings, open Guide and FAQ screens.
    await tester.tap(find.text('Настройки'));
    await tester.pumpAndSettle();
    expect(find.text('Инструкция по использованию'), findsOneWidget);
    expect(find.text('Частые вопросы (FAQ)'), findsOneWidget);

    await tester.tap(find.text('Инструкция по использованию'));
    await tester.pumpAndSettle();
    expect(find.text('Поставьте главную цель'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Частые вопросы (FAQ)'));
    await tester.pumpAndSettle();
    expect(find.text('Поиск по вопросам…'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    final ex = tester.takeException();
    expect(ex, isNull, reason: ex?.toString());
  });
}
