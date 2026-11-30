import 'package:material_ui/material_ui.dart';
import 'package:ant_budget/core/config/app_config.dart';
import 'package:ant_budget/core/theme/app_palette.dart';

/// App bar for screens outside the tab shell.
///
/// The back button stays first; the app name and page title sit to its right,
/// right-aligned like the redesigned page headers.
class SecondaryAppBar extends StatelessWidget implements PreferredSizeWidget {
  const SecondaryAppBar({super.key, required this.title, required this.onBack});

  final String title;
  final VoidCallback onBack;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final palette = context.designPalette;
    final theme = Theme.of(context);
    return AppBar(
      leading: IconButton(
        icon: const Icon(Icons.arrow_back),
        tooltip: MaterialLocalizations.of(context).backButtonTooltip,
        onPressed: onBack,
      ),
      title: SizedBox(
        width: double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              AppConfig.appName,
              textAlign: TextAlign.end,
              style: theme.textTheme.bodySmall?.copyWith(color: palette.muted),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 3),
              child: Text(
                title,
                textAlign: TextAlign.end,
                style: theme.textTheme.titleLarge,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
