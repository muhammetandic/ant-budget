import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ant_budget/core/values/category_icon.dart';
import 'package:ant_budget/features/categories/presentation/widgets/category_style_fields.dart';
import 'package:ant_budget/l10n/l10n.dart';

/// Style pickers keep the first six choices visible; "more" adds the rest.
void main() {
  int countKeyed(WidgetTester tester, String prefix) => tester
      .widgetList<Widget>(
        find.byWidgetPredicate(
          (widget) =>
              widget.key is ValueKey<String> &&
              (widget.key as ValueKey<String>).value.startsWith(prefix),
        ),
      )
      .length;

  testWidgets('icons and colours add new choices behind more', (tester) async {
    CategoryIcon? pickedIcon;
    int? pickedColor;

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('tr'),
        localizationsDelegates: [
            ...AppLocalizations.localizationsDelegates,
            ...GlobalMaterialLocalizations.delegates,
          ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(
            child: Column(
              children: [
                CategoryIconField(
                  icon: CategoryIconField.initialIcon,
                  color: CategoryColorField.initialColor,
                  onChanged: (icon) => pickedIcon = icon,
                ),
                CategoryColorField(
                  color: CategoryColorField.initialColor,
                  onChanged: (color) => pickedColor = color,
                ),
              ],
            ),
          ),
        ),
      ),
    );

    expect(CategoryIconField.initialIcon, CategoryIcon.groceries);
    expect(countKeyed(tester, 'iconChoice_'), 6);
    expect(countKeyed(tester, 'colorChoice_'), 6);
    expect(find.byKey(const ValueKey('iconChoice_health')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('iconChoice_entertainment')),
      findsNothing,
    );

    await tester.tap(find.byKey(const ValueKey('iconChoice_transport')));
    await tester.tap(find.byKey(const ValueKey('colorChoice_ff2e7d32')));
    await tester.tap(find.byType(TextButton).first);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byType(TextButton).last);
    await tester.tap(find.byType(TextButton).last);
    await tester.pumpAndSettle();

    expect(pickedIcon, CategoryIcon.transport);
    expect(pickedColor, 0xFF2E7D32);
    expect(countKeyed(tester, 'iconChoice_'), CategoryIcon.values.length);
    expect(countKeyed(tester, 'colorChoice_'), greaterThan(6));
    for (final icon in ['fuel', 'internet', 'furniture', 'music', 'tools']) {
      expect(find.byKey(ValueKey('iconChoice_$icon')), findsOneWidget);
    }
    for (final color in ['ff283593', 'ffff7043', 'ff8d6e63', 'ff78909c']) {
      expect(find.byKey(ValueKey('colorChoice_$color')), findsOneWidget);
    }
    expect(find.text('Daha az'), findsNWidgets(2));
  });

  testWidgets('first six stay visible when selection is outside', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('tr'),
        localizationsDelegates: [
            ...AppLocalizations.localizationsDelegates,
            ...GlobalMaterialLocalizations.delegates,
          ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(
            child: CategoryIconField(
              icon: CategoryIcon.other,
              color: CategoryColorField.initialColor,
              onChanged: (_) {},
            ),
          ),
        ),
      ),
    );

    expect(countKeyed(tester, 'iconChoice_'), 6);
    expect(find.byKey(const ValueKey('iconChoice_health')), findsOneWidget);
    expect(find.byKey(const ValueKey('iconChoice_other')), findsNothing);

    await tester.tap(find.byType(TextButton).first);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('iconChoice_other')), findsOneWidget);
  });
}
