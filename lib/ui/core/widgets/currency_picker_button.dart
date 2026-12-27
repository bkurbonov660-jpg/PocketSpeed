import 'package:material_ui/material_ui.dart';

import '../../../domain/models/app_currency.dart';
import '../app_controller.dart';
import '../app_theme.dart';
import '../formatters.dart';

/// Compact classic currency selector button (`RUB ▾`) opening a clean bottom sheet
/// with all 7 currencies and live exchange rate previews.
class CurrencyPickerButton extends StatelessWidget {
  const CurrencyPickerButton({
    super.key,
    required this.controller,
  });

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final c = context.pocket;
    final selected = controller.activeCurrency;

    return Semantics(
      button: true,
      label: 'Выбрать валюту отображения, сейчас ${selected.nameRu}',
      child: Material(
        color: c.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: c.border),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => _showCurrencySheet(context),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  selected.code,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: c.textPrimary,
                  ),
                ),
                const SizedBox(width: 2),
                Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: 18,
                  color: c.textSecondary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showCurrencySheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: context.pocket.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetCtx) {
        final c = sheetCtx.pocket;
        final current = controller.activeCurrency;
        final primary = controller.settings.primaryCurrency;

        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Валюта отображения',
                      style: Theme.of(sheetCtx).textTheme.titleLarge,
                    ),
                  ),
                  Text(
                    controller.rates.isFallback
                        ? 'Базовый курс'
                        : 'ЦБ РФ',
                    style: Theme.of(sheetCtx).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            Divider(height: 1, color: c.border),
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: AppCurrency.values.length,
                separatorBuilder: (_, _) =>
                    Divider(height: 1, indent: 64, color: c.border),
                itemBuilder: (ctx, index) {
                  final cur = AppCurrency.values[index];
                  final isSelected = cur == current;
                  final rateUnit = cur == AppCurrency.uzs
                      ? 10000.0
                      : cur == AppCurrency.krw
                          ? 1000.0
                          : cur == AppCurrency.kzt
                              ? 100.0
                              : 1.0;
                  final rateValue = controller.rates.convert(
                    rateUnit,
                    from: cur,
                    to: primary,
                  );

                  return ListTile(
                    leading: Container(
                      width: 38,
                      height: 38,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: isSelected ? c.primaryContainer : c.cardTint,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        cur.symbol,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: isSelected ? c.primary : c.textPrimary,
                        ),
                      ),
                    ),
                    title: Text(
                      '${cur.code} · ${cur.nameRu}',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight:
                            isSelected ? FontWeight.w700 : FontWeight.w500,
                        color: c.textPrimary,
                      ),
                    ),
                    subtitle: cur == primary
                        ? Text(
                            'Основная валюта',
                            style: TextStyle(fontSize: 12.5, color: c.primary),
                          )
                        : Text(
                            '${rateUnit.round()} ${cur.code} = ${AppFormatters.rate(rateValue)} ${primary.symbol}',
                            style: Theme.of(sheetCtx).textTheme.bodySmall,
                          ),
                    trailing: isSelected
                        ? Icon(Icons.check_rounded, color: c.primary, size: 22)
                        : null,
                    onTap: () {
                      controller.setActiveDisplayCurrency(cur);
                      Navigator.of(sheetCtx).pop();
                    },
                  );
                },
              ),
            ),
            SizedBox(height: sheetBottomPadding(sheetCtx, min: 16)),
          ],
        );
      },
    );
  }
}
