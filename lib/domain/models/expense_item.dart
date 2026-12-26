import 'package:material_ui/material_ui.dart';

import 'app_currency.dart';

/// Expense categories tailored to everyday personal finance in Russian.
enum ExpenseCategory {
  housing(
    label: 'Аренда и жильё',
    icon: Icons.home_work_rounded,
    colorValue: 0xFF0F5E8C,
  ),
  utilities(
    label: 'Коммуналка и связь',
    icon: Icons.bolt_rounded,
    colorValue: 0xFF0B7A75,
  ),
  food(
    label: 'Продукты',
    icon: Icons.shopping_basket_rounded,
    colorValue: 0xFF137A55,
  ),
  transport(
    label: 'Транспорт',
    icon: Icons.directions_transit_rounded,
    colorValue: 0xFF286996,
  ),
  social(
    label: 'На посиделки',
    icon: Icons.local_cafe_rounded,
    colorValue: 0xFF2B8A8E,
  ),
  health(
    label: 'Здоровье и спорт',
    icon: Icons.health_and_safety_rounded,
    colorValue: 0xFF1F8F6B,
  ),
  subscriptions(
    label: 'Подписки',
    icon: Icons.subscriptions_rounded,
    colorValue: 0xFF3E6C8A,
  ),
  family(
    label: 'Семья и подарки',
    icon: Icons.card_giftcard_rounded,
    colorValue: 0xFF43839C,
  ),
  other(
    label: 'Другое',
    icon: Icons.receipt_long_rounded,
    colorValue: 0xFF53758C,
  );

  const ExpenseCategory({
    required this.label,
    required this.icon,
    required this.colorValue,
  });

  final String label;
  final IconData icon;
  final int colorValue;

  static ExpenseCategory fromName(String? name) {
    for (final category in ExpenseCategory.values) {
      if (category.name == name) return category;
    }
    return ExpenseCategory.other;
  }
}

/// Regular monthly expense or one-time spending record.
class ExpenseItem {
  const ExpenseItem({
    required this.id,
    required this.title,
    required this.amount,
    required this.currency,
    required this.category,
    required this.isRecurring,
    required this.date,
    this.note = '',
    this.isPaid = false,
    this.paidDate,
  });

  final String id;
  final String title;
  final double amount;
  final AppCurrency currency;
  final ExpenseCategory category;
  final bool isRecurring;
  final DateTime date;
  final String note;
  final bool isPaid;
  final DateTime? paidDate;

  ExpenseItem copyWith({
    String? id,
    String? title,
    double? amount,
    AppCurrency? currency,
    ExpenseCategory? category,
    bool? isRecurring,
    DateTime? date,
    String? note,
    bool? isPaid,
    DateTime? paidDate,
    bool clearPaidDate = false,
  }) {
    return ExpenseItem(
      id: id ?? this.id,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      currency: currency ?? this.currency,
      category: category ?? this.category,
      isRecurring: isRecurring ?? this.isRecurring,
      date: date ?? this.date,
      note: note ?? this.note,
      isPaid: isPaid ?? this.isPaid,
      paidDate: clearPaidDate ? null : (paidDate ?? this.paidDate),
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'title': title,
      'amount': amount,
      'currency_code': currency.code,
      'category': category.name,
      'is_recurring': isRecurring ? 1 : 0,
      'date': date.toIso8601String(),
      'note': note,
      'is_paid': isPaid ? 1 : 0,
      'paid_date': paidDate?.toIso8601String(),
    };
  }

  factory ExpenseItem.fromMap(Map<String, Object?> map) {
    final paidStr = map['paid_date'] as String?;
    return ExpenseItem(
      id: map['id'] as String,
      title: map['title'] as String,
      amount: (map['amount'] as num).toDouble(),
      currency: AppCurrency.fromCode(map['currency_code'] as String?),
      category: ExpenseCategory.fromName(map['category'] as String?),
      isRecurring: (map['is_recurring'] as int? ?? 1) == 1,
      date: DateTime.parse(map['date'] as String),
      note: (map['note'] as String?) ?? '',
      isPaid: (map['is_paid'] as int? ?? 0) == 1,
      paidDate: paidStr != null && paidStr.isNotEmpty
          ? DateTime.tryParse(paidStr)
          : null,
    );
  }
}
