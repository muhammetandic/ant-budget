import 'package:flutter/material.dart';
import 'package:ant_budget/core/theme/app_palette.dart';

/// Shared shell for every modal create/edit form.
///
/// It owns the bottom-sheet padding, drag handle, title row, scrolling and the
/// pinned action area. Forms only supply their fields and their save button.
class FormSheetScaffold extends StatelessWidget {
  const FormSheetScaffold({
    super.key,
    required this.title,
    required this.child,
    this.actions = const <Widget>[],
    this.footer,
  });

  final String title;
  final Widget child;
  final List<Widget> actions;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        10,
        16,
        MediaQuery.viewInsetsOf(context).bottom + 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _FormSheetHeader(title: title, actions: actions),
          Flexible(
            child: SingleChildScrollView(child: child),
          ),
          if (footer != null) ...[
            const SizedBox(height: 12),
            footer!,
          ],
        ],
      ),
    );
  }
}

class _FormSheetHeader extends StatelessWidget {
  const _FormSheetHeader({required this.title, required this.actions});

  final String title;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final palette = context.designPalette;
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        children: [
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(
              color: palette.line,
              borderRadius: BorderRadius.circular(999),
            ),
          ),
          Row(
            children: [
              Expanded(
                child: Text(title, style: theme.textTheme.titleLarge),
              ),
              const SizedBox(width: 8),
              for (final action in actions) ...[
                action,
                const SizedBox(width: 4),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
