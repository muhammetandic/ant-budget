import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ant_budget/core/theme/app_palette.dart';
import 'package:ant_budget/core/utils/money_formatter.dart';
import 'package:ant_budget/core/values/money.dart';
import 'package:ant_budget/features/debts/presentation/providers/debt_providers.dart';
import 'package:ant_budget/l10n/l10n.dart';

/// Card summarizing pending claims, debts and the net position.
class DebtSummaryCard extends ConsumerWidget {
  const DebtSummaryCard({super.key, this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final palette = context.designPalette;
    final l10n = context.l10n;
    final language = l10n.localeName;
    final summary = ref.watch(debtSummaryProvider);
    final netColor = summary.netBalance.isNegative
        ? palette.negative
        : (summary.netBalance.isPositive ? palette.positive : palette.muted);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.debtsTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      MoneyFormatter.format(
                        summary.netBalance,
                        languageCode: language,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.end,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: netColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (onTap != null) ...[
                    const SizedBox(width: 4),
                    Icon(Icons.chevron_right, size: 20, color: palette.muted),
                  ],
                ],
              ),
              const SizedBox(height: 14),
              _TotalsPanel(
                claimsLabel: l10n.debtsTotalClaims,
                claims: summary.totalClaims,
                claimsColor: palette.positive,
                debtsLabel: l10n.debtsTotalDebts,
                debts: summary.totalDebts,
                debtsColor: palette.negative,
                language: language,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One raised panel holding both totals instead of two separate boxes.
class _TotalsPanel extends StatelessWidget {
  const _TotalsPanel({
    required this.claimsLabel,
    required this.claims,
    required this.claimsColor,
    required this.debtsLabel,
    required this.debts,
    required this.debtsColor,
    required this.language,
  });

  final String claimsLabel;
  final Money claims;
  final Color claimsColor;
  final String debtsLabel;
  final Money debts;
  final Color debtsColor;
  final String language;

  @override
  Widget build(BuildContext context) {
    final palette = context.designPalette;
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 10, 8, 10),
      decoration: BoxDecoration(
        color: palette.raised,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Expanded(
            child: _MiniStat(
              label: claimsLabel,
              value: claims,
              color: claimsColor,
              language: language,
            ),
          ),
          Container(
            width: 1,
            height: 36,
            color: palette.line,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _MiniStat(
              label: debtsLabel,
              value: debts,
              color: debtsColor,
              language: language,
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({
    required this.label,
    required this.value,
    required this.color,
    required this.language,
  });

  final String label;
  final Money value;
  final Color color;
  final String language;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = context.designPalette;
    final formatted = MoneyFormatter.format(value, languageCode: language);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          label,
          maxLines: 2,
          textAlign: TextAlign.center,
          style: theme.textTheme.labelSmall?.copyWith(color: palette.muted),
        ),
        const SizedBox(height: 6),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.center,
          child: Text(
            formatted,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}
