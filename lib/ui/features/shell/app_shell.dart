import 'package:material_ui/material_ui.dart';

import '../../core/app_controller.dart';
import '../../core/app_theme.dart';
import '../expenses/views/expenses_screen.dart';
import '../goals/views/goals_screen.dart';
import '../home/views/home_screen.dart';
import '../settings/views/settings_screen.dart';

/// Root 4-tab navigation shell («Главная», «Цели», «Расходы», «Настройки»).
class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.controller});

  final AppController controller;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_handleControllerEvents);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_handleControllerEvents);
    super.dispose();
  }

  void _handleControllerEvents() {
    if (!mounted) return;
    final celebration = widget.controller.consumeCelebration();
    if (celebration != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _showCelebrationDialog(celebration);
      });
    }

    final status = widget.controller.consumeStatusMessage();
    if (status.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(status)));
      });
    }
  }

  Future<void> _showCelebrationDialog(String message) {
    final c = context.pocket;
    return showDialog<void>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        icon: Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: c.successContainer,
            shape: BoxShape.circle,
          ),
          child: Icon(Icons.emoji_events_rounded, color: c.success, size: 32),
        ),
        title: const Text('Маленькая победа!'),
        content: Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 16),
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: c.success),
            onPressed: () => Navigator.of(dialogCtx).pop(),
            child: const Text('Отлично!'),
          ),
        ],
      ),
    );
  }

  void _navigateTab(int nextIndex) {
    setState(() => _index = nextIndex.clamp(0, 3));
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        if (widget.controller.isLoading) {
          return Scaffold(
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(color: context.pocket.primary),
                  const SizedBox(height: 16),
                  Text(
                    'Загружаем ваш спокойный план…',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          );
        }

        final pages = [
          HomeScreen(
            controller: widget.controller,
            onNavigateTab: _navigateTab,
          ),
          GoalsScreen(controller: widget.controller),
          ExpensesScreen(controller: widget.controller),
          SettingsScreen(controller: widget.controller),
        ];

        return Scaffold(
          body: IndexedStack(index: _index, children: pages),
          bottomNavigationBar: DecoratedBox(
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(color: context.pocket.border, width: 1),
              ),
            ),
            child: NavigationBar(
              selectedIndex: _index,
              onDestinationSelected: _navigateTab,
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home_rounded),
                  label: 'Главная',
                ),
                NavigationDestination(
                  icon: Icon(Icons.flag_outlined),
                  selectedIcon: Icon(Icons.flag_rounded),
                  label: 'Цели',
                ),
                NavigationDestination(
                  icon: Icon(Icons.account_balance_wallet_outlined),
                  selectedIcon: Icon(Icons.account_balance_wallet_rounded),
                  label: 'Расходы',
                ),
                NavigationDestination(
                  icon: Icon(Icons.settings_outlined),
                  selectedIcon: Icon(Icons.settings_rounded),
                  label: 'Настройки',
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
