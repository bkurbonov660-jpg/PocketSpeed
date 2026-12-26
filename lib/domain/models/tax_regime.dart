/// Tax regimes supported by the built-in calculator.
enum TaxRegime {
  ndfl13(
    id: 'ndfl_13',
    label: 'НДФЛ 13%',
    shortLabel: 'НДФЛ 13%',
    description: 'Классический подоходный налог для наёмных сотрудников',
    fixedRate: 0.13,
  ),
  npd6(
    id: 'npd_6',
    label: 'Самозанятость (НПД 6%)',
    shortLabel: 'НПД 6%',
    description: 'Налог на профессиональный доход для работы с компаниями',
    fixedRate: 0.06,
  ),
  none(
    id: 'none',
    label: 'Без налога (0%)',
    shortLabel: 'Без налога',
    description: 'Расчёт напрямую по чистой сумме на руки',
    fixedRate: 0.0,
  ),
  custom(
    id: 'custom',
    label: 'Своя ставка',
    shortLabel: 'Своя ставка',
    description: 'Гибкая настройка процента налога под вашу ситуацию',
    fixedRate: null,
  );

  const TaxRegime({
    required this.id,
    required this.label,
    required this.shortLabel,
    required this.description,
    required this.fixedRate,
  });

  final String id;
  final String label;
  final String shortLabel;
  final String description;
  final double? fixedRate;

  double effectiveRate(double customRate) {
    final raw = fixedRate ?? customRate;
    return raw.clamp(0.0, 0.70);
  }

  static TaxRegime fromId(String? id) {
    for (final regime in TaxRegime.values) {
      if (regime.id == id) return regime;
    }
    return TaxRegime.ndfl13;
  }
}
