import 'package:material_ui/material_ui.dart';

import '../../core/app_controller.dart';
import '../../core/app_theme.dart';
import '../expenses/views/expenses_screen.dart';
import '../goals/views/goals_screen.dart';
import '../home/views/home_screen.dart';
import '../settings/views/settings_screen.dart';

/// Root 4-tab shell with a compact floating pill dock on a solid canvas apron
/// so scrolling content is NEVER hidden or clipped behind the bottom navigation bar.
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
        backgroundColor: c.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Отлично!'),
        content: Text(
          message,
          style: TextStyle(fontSize: 15, color: c.textPrimary),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(dialogCtx).pop(),
            child: const Text('Дальше'),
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
              child: CircularProgressIndicator(color: context.pocket.primary),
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

        final c = context.pocket;
        final isLight = Theme.of(context).brightness == Brightness.light;
        final dockActive = isLight ? const Color(0xFF39E5A5) : c.primary;
        final dockInactive = Colors.white.withValues(alpha: 0.65);

        return Scaffold(
          // Keep extendBody false so the bottom edge of every list & text is 100% readable!
          extendBody: false,
          body: IndexedStack(index: _index, children: pages),
          bottomNavigationBar: ColoredBox(
            color: c.canvas,
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
                child: Container(
                  height: 58,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 5, vertical: 5),
                  decoration: BoxDecoration(
                    color: c.dockBg,
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(color: c.dockBorder, width: 1),
                  ),
                  child: Row(
                    children: [
                      _DockItem(
                        icon: Icons.bolt_rounded,
                        label: 'План',
                        selected: _index == 0,
                        activeColor: dockActive,
                        inactiveColor: dockInactive,
                        onTap: () => _navigateTab(0),
                      ),
                      _DockItem(
                        icon: Icons.flag_rounded,
                        label: 'Цели',
                        selected: _index == 1,
                        activeColor: dockActive,
                        inactiveColor: dockInactive,
                        onTap: () => _navigateTab(1),
                      ),
                      _DockItem(
                        icon: Icons.receipt_long_rounded,
                        label: 'Траты',
                        selected: _index == 2,
                        activeColor: dockActive,
                        inactiveColor: dockInactive,
                        onTap: () => _navigateTab(2),
                      ),
                      _DockItem(
                        icon: Icons.tune_rounded,
                        label: 'Ещё',
                        selected: _index == 3,
                        activeColor: dockActive,
                        inactiveColor: dockInactive,
                        onTap: () => _navigateTab(3),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _DockItem extends StatelessWidget {
  const _DockItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.activeColor,
    required this.inactiveColor,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final Color activeColor;
  final Color inactiveColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Material(
        color: selected
            ? activeColor.withValues(alpha: 0.16)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(24),
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: onTap,
          child: SizedBox(
            height: double.infinity,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: 20,
                  color: selected ? activeColor : inactiveColor,
                ),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    color: selected ? activeColor : inactiveColor,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
