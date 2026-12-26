import 'app_currency.dart';

enum TransactionType {
  income(label: 'Доход'),
  goalDeposit(label: 'Пополнение цели'),
  emergencyDeposit(label: 'В резервный фонд'),
  expense(label: 'Расход'),
  goalWithdrawal(label: 'Снятие из цели');

  const TransactionType({required this.label});
  final String label;

  static TransactionType fromName(String? name) {
    for (final item in TransactionType.values) {
      if (item.name == name) return item;
    }
    return TransactionType.goalDeposit;
  }
}

/// History entry for incomes, deposits, auto-splits, and expenses.
class FinanceTransaction {
  const FinanceTransaction({
    required this.id,
    required this.type,
    required this.title,
    required this.amount,
    required this.currency,
    required this.date,
    this.goalId,
    this.splitSummary = '',
    this.allocatedExpenses = 0,
  });

  final String id;
  final TransactionType type;
  final String title;
  final double amount;
  final AppCurrency currency;
  final DateTime date;
  final String? goalId;
  final String splitSummary;

  /// Portion of an income automatically reserved for living expenses this month.
  final double allocatedExpenses;

  bool get isPositive =>
      type == TransactionType.income ||
      type == TransactionType.goalDeposit ||
      type == TransactionType.emergencyDeposit;

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'type': type.name,
      'title': title,
      'amount': amount,
      'currency_code': currency.code,
      'date': date.toIso8601String(),
      'goal_id': goalId,
      'split_summary': splitSummary,
      'allocated_expenses': allocatedExpenses,
    };
  }

  factory FinanceTransaction.fromMap(Map<String, Object?> map) {
    return FinanceTransaction(
      id: map['id'] as String,
      type: TransactionType.fromName(map['type'] as String?),
      title: map['title'] as String,
      amount: (map['amount'] as num).toDouble(),
      currency: AppCurrency.fromCode(map['currency_code'] as String?),
      date: DateTime.parse(map['date'] as String),
      goalId: map['goal_id'] as String?,
      splitSummary: (map['split_summary'] as String?) ?? '',
      allocatedExpenses:
          (map['allocated_expenses'] as num?)?.toDouble() ?? 0.0,
    );
  }
}
