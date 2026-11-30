import 'package:material_ui/material_ui.dart';
import 'package:ant_budget/core/theme/app_palette.dart';

/// Page heading used by every redesigned screen.
class ScreenHeader extends StatelessWidget {
  const ScreenHeader({
    super.key,
    required this.title,
    this.eyebrow,
    this.actions = const <Widget>[],
  });

  final String title;
  final String? eyebrow;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final palette = context.designPalette;
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 8, 0, 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (eyebrow != null)
                  Text(
                    eyebrow!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: palette.muted,
                    ),
                  ),
                Padding(
                  padding: EdgeInsets.only(top: eyebrow == null ? 0 : 3),
                  child: Text(title, style: theme.textTheme.titleLarge),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          ...actions,
        ],
      ),
    );
  }
}
