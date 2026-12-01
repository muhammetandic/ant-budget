import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ant_budget/core/theme/app_theme.dart';
import 'package:ant_budget/features/dashboard/presentation/widgets/dashboard_add_menu.dart';
import 'package:ant_budget/l10n/l10n.dart';

/// Receipt scanning must be reachable from the overview's add control without
/// a separate permanent button.
void main() {
  testWidgets('add button reveals receipt scan and transaction actions', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark(),
        locale: const Locale('tr'),
        localizationsDelegates: [
            ...AppLocalizations.localizationsDelegates,
            ...GlobalMaterialLocalizations.delegates,
          ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(floatingActionButton: DashboardAddMenu()),
      ),
    );

    expect(find.text('Fiş tara'), findsNothing);
    expect(find.text('İşlem ekle'), findsNothing);

    await tester.tap(find.text('Ekle'));
    await tester.pumpAndSettle();

    expect(find.text('Fiş tara'), findsOneWidget);
    expect(find.text('İşlem ekle'), findsOneWidget);

    // Only the trigger is a FAB. Both options share one neutral style, so
    // neither reads as the selected action.
    expect(find.byType(FloatingActionButton), findsOneWidget);
    final scan = tester.widget<Material>(
      find
          .ancestor(of: find.text('Fiş tara'), matching: find.byType(Material))
          .first,
    );
    final add = tester.widget<Material>(
      find
          .ancestor(
            of: find.text('İşlem ekle'),
            matching: find.byType(Material),
          )
          .first,
    );
    expect(scan.color, add.color);
    expect(scan.elevation, 0);
    expect(add.elevation, 0);
  });
}
