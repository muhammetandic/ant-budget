import 'package:material_ui/material_ui.dart';
import 'package:ant_budget/core/theme/app_palette.dart';

/// Rounded preview-style card with an optional titled header.
///
/// Screens compose their content into [child] instead of repeating padding and
/// border definitions.
class PanelCard extends StatelessWidget {
  const PanelCard({
    super.key,
    this.title,
    this.subtitle,
    this.action,
    this.child,
    this.padding = const EdgeInsets.fromLTRB(16, 14, 16, 16),
  });

  final String? title;
  final String? subtitle;
  final Widget? action;
  final Widget? child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final palette = context.designPalette;
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (title != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 12, 10),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title!, style: theme.textTheme.titleMedium),
                        if (subtitle != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 3),
                            child: Text(
                              subtitle!,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: palette.muted,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  // ignore: use_null_aware_elements
                  if (action case final action?) action,
                ],
              ),
            ),
          if (child != null) Padding(padding: padding, child: child!),
        ],
      ),
    );
  }
}
