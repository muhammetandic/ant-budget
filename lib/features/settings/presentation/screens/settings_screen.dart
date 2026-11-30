import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ant_budget/app/router/app_routes.dart';
import 'package:ant_budget/core/presentation/secondary_app_bar.dart';
import 'package:ant_budget/l10n/generated/app_localizations.dart';
import 'package:ant_budget/features/settings/presentation/widgets/backup_section.dart';
import 'package:ant_budget/features/settings/presentation/widgets/account_section.dart';
import 'package:ant_budget/features/settings/presentation/widgets/about_section.dart';

/// Settings screen with backup, account, and app info sections.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  static const String routeName = '/settings';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: SecondaryAppBar(
        title: l10n.settingsTitle,
        onBack: () {
          if (context.canPop()) {
            context.pop();
          } else {
            context.go(AppRoutes.dashboard);
          }
        },
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 104),
        children: [
          const AccountSection(),
          const SizedBox(height: 12),
          const BackupSection(),
          const SizedBox(height: 12),
          const AboutSection(),
        ],
      ),
    );
  }
}
