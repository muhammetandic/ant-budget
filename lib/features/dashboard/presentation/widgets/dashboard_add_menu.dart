import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:ant_budget/app/router/app_routes.dart';
import 'package:ant_budget/core/theme/app_palette.dart';
import 'package:ant_budget/l10n/l10n.dart';

/// Shared "add" control: one FAB that reveals two equally weighted actions.
///
/// The options are plain tinted buttons, not floating action buttons, so neither
/// looks like the active control when the menu is open.
class DashboardAddMenu extends StatefulWidget {
  const DashboardAddMenu({super.key});

  @override
  State<DashboardAddMenu> createState() => _DashboardAddMenuState();
}

class _DashboardAddMenuState extends State<DashboardAddMenu> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        AnimatedSize(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          alignment: Alignment.bottomCenter,
          child: _open
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    _Action(
                      key: const ValueKey('dashboardScanAction'),
                      icon: Icons.document_scanner_outlined,
                      label: l10n.scanTitle,
                      onPressed: () => _go(AppRoutes.scan),
                    ),
                    const SizedBox(height: 10),
                    _Action(
                      key: const ValueKey('dashboardAddTransactionAction'),
                      icon: Icons.receipt_long_outlined,
                      label: l10n.addTransactionTitle,
                      onPressed: () => _go(AppRoutes.addTransaction),
                    ),
                    const SizedBox(height: 10),
                  ],
                )
              : const SizedBox.shrink(),
        ),
        // Screen readers announce both the control and whether its menu opened.
        MergeSemantics(
          child: Semantics(
            expanded: _open,
            child: FloatingActionButton.extended(
              heroTag: 'dashboardAddMenu',
              onPressed: () => setState(() => _open = !_open),
              icon: Icon(_open ? Icons.close : Icons.add),
              label: Text(l10n.actionAdd),
            ),
          ),
        ),
      ],
    );
  }

  void _go(String route) {
    setState(() => _open = false);
    context.push(route);
  }
}

class _Action extends StatelessWidget {
  const _Action({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final palette = context.designPalette;
    final border = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: BorderSide(color: palette.line),
    );

    return Material(
      color: palette.raised,
      elevation: 0,
      shadowColor: Colors.transparent,
      shape: border,
      child: Tooltip(
        message: label,
        excludeFromSemantics: true,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 22, color: palette.text),
                const SizedBox(width: 10),
                Text(
                  label,
                  style: TextStyle(
                    color: palette.text,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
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
