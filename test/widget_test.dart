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

class _InMemoryRepository extends FinanceRepository {
  _InMemoryRepository({required bool empty})
      : super(
          databaseService: LocalDatabaseService(),
          currencyApiService: CurrencyApiService(),
          notificationService: NotificationService(),
        ) {
    if (empty) {
      _goals = [];
      _expenses = [];
      _transactions = [];
      return;
    }
    final now = DateTime.now();
    _goals = [
      FinancialGoal(
        id: 'goal_phone',
        title: 'Новый телефон',
        targetAmount: 100000,
        savedAmount: 20000,
        currency: AppCurrency.rub,
        deadline: DateTime(now.year + 1, now.month, now.day),
        createdAt: now,
        isPrimary: true,
        iconKey: GoalIconKey.laptop,
      ),
    ];
    _expenses = [
      ExpenseItem(
        id: 'exp_rent',
        title: 'Аренда и еда',
        amount: 30000,
        currency: AppCurrency.rub,
        category: ExpenseCategory.housing,
        isRecurring: true,
        date: now,
      ),
      ExpenseItem(
        id: 'exp_gift',
        title: 'Подарок другу',
        amount: 5000,
        currency: AppCurrency.rub,
        category: ExpenseCategory.family,
        isRecurring: false,
        date: now,
      ),
    ];
    _transactions = [];
  }

  late List<FinancialGoal> _goals;
  late List<ExpenseItem> _expenses;
  late List<FinanceTransaction> _transactions;
  AppSettings _settings = const AppSettings();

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

  testWidgets('Empty state has zero demo button and zero phantom numbers',
      (WidgetTester tester) async {
    // Compact 360x740 Android viewport
    tester.view.physicalSize = const Size(1080, 2220);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);

    final controller =
        AppController(repository: _InMemoryRepository(empty: true));
    await controller.initialize();
    await tester.pumpWidget(PocketSpeedApp(controller: controller));
    await tester.pumpAndSettle();

    expect(find.text('Посчитаем,\nсколько копить'), findsOneWidget);
    expect(find.text('Поставить первую цель'), findsOneWidget);
    expect(find.textContaining('Посмотреть на примере'), findsNothing);
    expect(find.textContaining('12 500'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Income closes unpaid one-time expense, fills monthly pool, and renders legal docs on 360dp',
      (WidgetTester tester) async {
    // Compact 360x740 Android viewport
    tester.view.physicalSize = const Size(1080, 2220);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);

    final controller =
        AppController(repository: _InMemoryRepository(empty: false));
    await controller.initialize();
    await tester.pumpWidget(PocketSpeedApp(controller: controller));
    await tester.pumpAndSettle();

    // Open Income sheet -> warning for unpaid one-time expense must show!
    await tester.tap(find.text('Доход'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Есть незакрытые разовые траты'), findsOneWidget);
    expect(find.text('Подарок другу'), findsOneWidget);

    // Close the sheet cleanly and run auto-split + closing via controller.
    Navigator.of(tester.element(find.text('Новый доход'))).pop();
    await tester.pumpAndSettle();

    await controller.addIncomeWithAutoSplit(
      title: 'Зарплата',
      amount: 105000,
      currency: AppCurrency.rub,
      applyAutoSplit: true,
      closeOneTimeExpenseIds: ['exp_gift'],
    );
    await tester.pumpAndSettle();

    // Verify 105 000 - 5 000 = 100 000 split -> 30 000 went to living expenses pool!
    expect(controller.expensesAllocatedThisMonth, closeTo(30000, 0.1));
    expect(controller.unpaidOneTimeExpenses, isEmpty);

    // Open Траты tab and check the live pool card & closed badge.
    await tester.tap(find.text('Траты'));
    await tester.pumpAndSettle();
    expect(find.text('На расходы в этом месяце'), findsOneWidget);
    expect(find.textContaining('30\u00A0000'), findsWidgets);
    await tester.scrollUntilVisible(
      find.text('✓ Закрыта'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('✓ Закрыта'), findsOneWidget);

    // Open Ещё tab -> no demo button, legal docs open cleanly.
    await tester.tap(find.text('Ещё'));
    await tester.pumpAndSettle();
    expect(find.text('Показать пример'), findsNothing);

    await tester.scrollUntilVisible(
      find.text('Политика конфиденциальности'),
      250,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Политика конфиденциальности'));
    await tester.pumpAndSettle();
    expect(find.text('1. Общие положения'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Пользовательское соглашение'));
    await tester.pumpAndSettle();
    expect(find.text('1. Принятие условий'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    final ex = tester.takeException();
    expect(ex, isNull, reason: ex?.toString());
  });

  testWidgets(
      'v4.1 help sheet clears bottom gesture bar, custom cushion saves, and What-If works',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2220);
    tester.view.devicePixelRatio = 3.0;
    tester.view.viewPadding = const FakeViewPadding(top: 108, bottom: 108);
    tester.view.padding = const FakeViewPadding(top: 108, bottom: 108);
    addTearDown(tester.view.reset);

    final controller =
        AppController(repository: _InMemoryRepository(empty: false));
    await controller.initialize();
    await tester.pumpWidget(PocketSpeedApp(controller: controller));
    await tester.pumpAndSettle();

    // 1. Home shows golden «Сегодня» bar & «Что если?» button
    expect(find.textContaining('Сегодня:'), findsOneWidget);
    expect(find.text('Что если?'), findsOneWidget);

    // 2. Tap «+ Норма» -> opens deposit sheet with prefilled amount
    await tester.tap(find.text('+ Норма'));
    await tester.pumpAndSettle();
    expect(find.text('Отложить'), findsOneWidget);
    final field = tester.widget<TextField>(find.byType(TextField).first);
    expect(field.controller?.text, isNotEmpty);
    Navigator.of(tester.element(find.text('Отложить'))).pop();
    await tester.pumpAndSettle();

    // 3. Tap «Что если?» -> opens interactive Goal Accelerator
    await tester.tap(find.text('Что если?'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Готово '), findsOneWidget);
    expect(find.textContaining('раньше'), findsOneWidget);
    Navigator.of(tester.element(find.textContaining('Готово '))).pop();
    await tester.pumpAndSettle();

    // 4. Open Help topic sheet -> «Понятно» button sits cleanly above 36dp gesture bar (y <= 704)
    await tester.tap(find.byTooltip('Подсказки и FAQ'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Доход и налог ?'));
    await tester.pumpAndSettle();
    final okBtn = find.widgetWithText(FilledButton, 'Понятно');
    expect(okBtn, findsOneWidget);
    final btnRect = tester.getRect(okBtn);
    expect(btnRect.bottom, lessThanOrEqualTo(740 - 36 + 0.5));
    await tester.tap(okBtn);
    await tester.pumpAndSettle();

    // 5. Goals tab -> enable Заначка -> set custom amount 350000 -> NOT overwritten!
    await tester.tap(find.text('Цели'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Включить заначку'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Включить заначку'));
    await tester.pumpAndSettle();
    ScaffoldMessenger.of(tester.element(find.text('Цели').first))
        .clearSnackBars();
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Сумма'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Сумма'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Своя сумма'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, '350000');
    await tester.tap(find.widgetWithText(FilledButton, 'Сохранить'));
    await tester.pumpAndSettle();

    expect(controller.settings.emergencyUseCustomTarget, isTrue);
    expect(controller.plan.emergencyRecommendedTotal, closeTo(350000, 0.1));
    expect(find.text('Своя сумма подушки'), findsOneWidget);

    final ex = tester.takeException();
    expect(ex, isNull, reason: ex?.toString());
  });
}
