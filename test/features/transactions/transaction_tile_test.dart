import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ant_budget/core/utils/date_formatter.dart';
import 'package:ant_budget/core/utils/money_formatter.dart';
import 'package:ant_budget/core/values/category_icon.dart';
import 'package:ant_budget/core/values/currency.dart';
import 'package:ant_budget/core/values/money.dart';
import 'package:ant_budget/core/values/transaction_kind.dart';
import 'package:ant_budget/core/theme/app_theme.dart';
import 'package:ant_budget/features/categories/domain/entities/category.dart';
import 'package:ant_budget/features/transactions/domain/entities/transaction.dart';
import 'package:ant_budget/features/transactions/presentation/widgets/transaction_tile.dart';
import 'package:ant_budget/l10n/l10n.dart';

/// The row keeps only the description on the left. Direction is already carried
/// by the sign and colour, so the date moves under the amount.
void main() {
  testWidgets('shows description on the left and date under the amount', (
    tester,
  ) async {
    final date = DateTime(2026, 11, 28, 14, 30);
    final currency = Currency.turkishLira;
    final amount = Money(12050, currency);
    final description = 'Market alışverişi için uzun açıklama';
    final category = Category(
      id: 1,
      name: 'Groceries',
      icon: CategoryIcon.groceries,
      colorValue: 0xFF4CAF50,
      isDefault: true,
    );
    final transaction = Transaction(
      id: 1,
      amount: amount,
      categoryId: 1,
      occurredAt: date,
      kind: TransactionKind.expense,
      description: description,
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        locale: const Locale('tr'),
        localizationsDelegates: [
            ...AppLocalizations.localizationsDelegates,
            ...GlobalMaterialLocalizations.delegates,
          ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: TransactionTile(transaction: transaction, category: category),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Gider'), findsNothing);
    expect(find.text('Gelir'), findsNothing);
    expect(find.text('Market'), findsNothing);

    final title = tester.widget<Text>(find.text(description));
    expect(title.maxLines, 2);
    expect(title.overflow, TextOverflow.ellipsis);

    final amountLabel = '-${MoneyFormatter.format(amount, languageCode: 'tr')}';
    final dateLabel = DateFormatter.short(date, languageCode: 'tr');
    expect(find.text(dateLabel), findsOneWidget);

    final trailing = find
        .ancestor(of: find.text(amountLabel), matching: find.byType(Column))
        .first;
    final trailingTexts = tester
        .widget<Column>(trailing)
        .children
        .whereType<Text>()
        .map((text) => text.data)
        .toList();
    expect(trailingTexts.first, amountLabel);
    expect(trailingTexts.last, dateLabel);
  });
}
