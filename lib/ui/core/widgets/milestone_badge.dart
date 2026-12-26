import 'package:material_ui/material_ui.dart';

import '../../../domain/calculators/finance_calculator.dart';
import '../app_theme.dart';

/// Displays small intermediate win badges (10/25/50/75/100%) to sustain motivation.
class MilestoneStrip extends StatelessWidget {
  const MilestoneStrip({super.key, required this.progress});

  final double progress;

  @override
  Widget build(BuildContext context) {
    final c = context.pocket;
    final items = FinanceCalculator.milestonesFor(progress);

    return Row(
      children: [
        for (int i = 0; i < items.length; i++) ...[
          Expanded(
            child: Column(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: items[i].reached ? c.successContainer : c.cardTint,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: items[i].reached ? c.success : c.border,
                      width: items[i].reached ? 2 : 1,
                    ),
                  ),
                  child: Icon(
                    items[i].reached
                        ? Icons.check_rounded
                        : Icons.flag_outlined,
                    size: 18,
                    color: items[i].reached ? c.success : c.textSecondary,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  '${items[i].percent}%',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight:
                        items[i].reached ? FontWeight.w800 : FontWeight.w600,
                    color: items[i].reached ? c.success : c.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          if (i < items.length - 1)
            Expanded(
              child: Container(
                height: 3,
                margin: const EdgeInsets.only(bottom: 18),
                decoration: BoxDecoration(
                  color: items[i + 1].reached ? c.success : c.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
        ],
      ],
    );
  }
}
