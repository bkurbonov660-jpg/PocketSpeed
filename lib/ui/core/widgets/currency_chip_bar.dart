import 'package:material_ui/material_ui.dart';

import '../../../domain/models/app_currency.dart';
import '../app_theme.dart';

/// Quick horizontal currency switcher for all 7 supported currencies.
class CurrencyChipBar extends StatelessWidget {
  const CurrencyChipBar({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final AppCurrency selected;
  final ValueChanged<AppCurrency> onSelected;

  @override
  Widget build(BuildContext context) {
    final c = context.pocket;
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: AppCurrency.values.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final currency = AppCurrency.values[index];
          final isSelected = currency == selected;
          return Semantics(
            button: true,
            selected: isSelected,
            label: 'Показать суммы в валюте ${currency.nameRu}',
            child: InkWell(
              borderRadius: BorderRadius.circular(24),
              onTap: () => onSelected(currency),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: isSelected ? c.primary : c.card,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: isSelected ? c.primary : c.border,
                    width: 1.2,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      currency.flag,
                      style: const TextStyle(fontSize: 15),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      currency.code,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: isSelected
                            ? Theme.of(context).colorScheme.onPrimary
                            : c.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
