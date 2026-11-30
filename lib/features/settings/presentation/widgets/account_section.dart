import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ant_budget/core/presentation/failure_message.dart';
import 'package:ant_budget/core/presentation/panel_card.dart';
import 'package:ant_budget/core/theme/app_palette.dart';
import 'package:ant_budget/l10n/generated/app_localizations.dart';
import 'package:ant_budget/features/settings/presentation/providers/settings_providers.dart';

/// Account section showing Google sign-in status.
class AccountSection extends ConsumerWidget {
  const AccountSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final palette = context.designPalette;
    final theme = Theme.of(context);
    final account = ref.watch(googleSignInAccountProvider).value;
    final isSignedIn = account != null;
    final statusColor = isSignedIn ? palette.positive : palette.muted;

    return PanelCard(
      title: l10n.settingsAccountSection,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
            decoration: BoxDecoration(
              color: palette.raised,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                Icon(
                  isSignedIn
                      ? Icons.check_circle
                      : Icons.account_circle_outlined,
                  color: statusColor,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    isSignedIn
                        ? l10n.settingsAccountSignedIn(account.email)
                        : l10n.settingsAccountNotSignedIn,
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: isSignedIn
                ? OutlinedButton.icon(
                    onPressed: () async {
                      try {
                        await ref.read(signOutFromGoogleUseCaseProvider)();
                      } catch (error) {
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(failureMessageOf(context, error)),
                          ),
                        );
                      }
                    },
                    icon: const Icon(Icons.logout),
                    label: Text(l10n.settingsAccountSignOut),
                  )
                : FilledButton.icon(
                    onPressed: () async {
                      final messenger = ScaffoldMessenger.of(context);
                      try {
                        final success = await ref.read(
                          signInToGoogleUseCaseProvider,
                        )();
                        if (!context.mounted) return;
                        messenger.showSnackBar(
                          SnackBar(
                            content: Text(
                              success
                                  ? l10n.settingsAccountSignedInSuccess
                                  : l10n.settingsAccountSignInFailed,
                            ),
                          ),
                        );
                      } catch (error) {
                        if (!context.mounted) return;
                        messenger.showSnackBar(
                          SnackBar(
                            content: Text(failureMessageOf(context, error)),
                          ),
                        );
                      }
                    },
                    icon: const Icon(Icons.login),
                    label: Text(l10n.settingsAccountSignIn),
                  ),
          ),
        ],
      ),
    );
  }
}
