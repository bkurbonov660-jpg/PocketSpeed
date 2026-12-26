import 'package:material_ui/material_ui.dart';

import 'app_currency.dart';

/// Visual category / icon presets for financial goals.
enum GoalIconKey {
  apartment(icon: Icons.home_rounded, label: 'Жильё'),
  shield(icon: Icons.shield_rounded, label: 'Резерв'),
  travel(icon: Icons.flight_takeoff_rounded, label: 'Поездка'),
  car(icon: Icons.directions_car_rounded, label: 'Авто'),
  education(icon: Icons.school_rounded, label: 'Обучение'),
  laptop(icon: Icons.laptop_mac_rounded, label: 'Техника'),
  health(icon: Icons.favorite_rounded, label: 'Здоровье'),
  savings(icon: Icons.savings_rounded, label: 'Накопления');

  const GoalIconKey({required this.icon, required this.label});

  final IconData icon;
  final String label;

  static GoalIconKey fromName(String? name) {
    for (final item in GoalIconKey.values) {
      if (item.name == name) return item;
    }
    return GoalIconKey.savings;
  }
}

/// Immutable financial goal domain model.
class FinancialGoal {
  const FinancialGoal({
    required this.id,
    required this.title,
    required this.targetAmount,
    required this.savedAmount,
    required this.currency,
    required this.deadline,
    required this.createdAt,
    this.isPrimary = false,
    this.isEmergencyFund = false,
    this.iconKey = GoalIconKey.savings,
    this.colorValue = 0xFF0F5E8C,
    this.note = '',
  });

  final String id;
  final String title;
  final double targetAmount;
  final double savedAmount;
  final AppCurrency currency;
  final DateTime deadline;
  final DateTime createdAt;
  final bool isPrimary;
  final bool isEmergencyFund;
  final GoalIconKey iconKey;
  final int colorValue;
  final String note;

  double get progress {
    if (targetAmount <= 0) return 0;
    return (savedAmount / targetAmount).clamp(0.0, 1.0);
  }

  double get remainingAmount =>
      (targetAmount - savedAmount).clamp(0.0, double.infinity);

  bool get isCompleted => targetAmount > 0 && savedAmount >= targetAmount;

  int daysLeft({DateTime? from}) {
    final now = from ?? DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final end = DateTime(deadline.year, deadline.month, deadline.day);
    final diff = end.difference(today).inDays;
    return diff < 0 ? 0 : diff;
  }

  double monthsLeft({DateTime? from}) {
    final days = daysLeft(from: from);
    if (days <= 0) return 1.0;
    return (days / 30.4375).clamp(1 / 30.4375, 1200.0);
  }

  FinancialGoal copyWith({
    String? id,
    String? title,
    double? targetAmount,
    double? savedAmount,
    AppCurrency? currency,
    DateTime? deadline,
    DateTime? createdAt,
    bool? isPrimary,
    bool? isEmergencyFund,
    GoalIconKey? iconKey,
    int? colorValue,
    String? note,
  }) {
    return FinancialGoal(
      id: id ?? this.id,
      title: title ?? this.title,
      targetAmount: targetAmount ?? this.targetAmount,
      savedAmount: savedAmount ?? this.savedAmount,
      currency: currency ?? this.currency,
      deadline: deadline ?? this.deadline,
      createdAt: createdAt ?? this.createdAt,
      isPrimary: isPrimary ?? this.isPrimary,
      isEmergencyFund: isEmergencyFund ?? this.isEmergencyFund,
      iconKey: iconKey ?? this.iconKey,
      colorValue: colorValue ?? this.colorValue,
      note: note ?? this.note,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'title': title,
      'target_amount': targetAmount,
      'saved_amount': savedAmount,
      'currency_code': currency.code,
      'deadline': deadline.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
      'is_primary': isPrimary ? 1 : 0,
      'is_emergency': isEmergencyFund ? 1 : 0,
      'icon_key': iconKey.name,
      'color_value': colorValue,
      'note': note,
    };
  }

  factory FinancialGoal.fromMap(Map<String, Object?> map) {
    return FinancialGoal(
      id: map['id'] as String,
      title: map['title'] as String,
      targetAmount: (map['target_amount'] as num).toDouble(),
      savedAmount: (map['saved_amount'] as num).toDouble(),
      currency: AppCurrency.fromCode(map['currency_code'] as String?),
      deadline: DateTime.parse(map['deadline'] as String),
      createdAt: DateTime.parse(map['created_at'] as String),
      isPrimary: (map['is_primary'] as int? ?? 0) == 1,
      isEmergencyFund: (map['is_emergency'] as int? ?? 0) == 1,
      iconKey: GoalIconKey.fromName(map['icon_key'] as String?),
      colorValue: (map['color_value'] as int?) ?? 0xFF0F5E8C,
      note: (map['note'] as String?) ?? '',
    );
  }
}
