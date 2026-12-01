import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ant_budget/core/values/transaction_kind.dart';
import 'package:ant_budget/features/transactions/presentation/widgets/transaction_form_fields.dart';
import 'package:ant_budget/l10n/l10n.dart';

void main() {
  testWidgets('shows the selected merchant in the visible field', (
    tester,
  ) async {
    final merchant = TextEditingController();
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: [
            ...AppLocalizations.localizationsDelegates,
            ...GlobalMaterialLocalizations.delegates,
          ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: TransactionFormFields(
            amountController: TextEditingController(),
            descriptionController: TextEditingController(),
            merchantController: merchant,
            merchantOptions: const ['Market Street', 'Migros'],
            kind: TransactionKind.expense,
            categoryId: 1,
            categories: const [],
            onKindChanged: (_) {},
            onCategoryChanged: (_) {},
          ),
        ),
      ),
    );

    await tester.enterText(find.byType(TextFormField).at(1), 'mar');
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ListTile, 'Market Street').last);
    await tester.pumpAndSettle();

    expect(merchant.text, 'Market Street');
    final visible = tester
        .widget<TextFormField>(find.byType(TextFormField).at(1))
        .controller!;
    expect(visible.text, 'Market Street');
  });
}
