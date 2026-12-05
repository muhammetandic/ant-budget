import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ant_budget/core/theme/app_theme.dart';

void main() {
  testWidgets('nav bar golden', (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 640));
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          body: const SizedBox.expand(),
          bottomNavigationBar: NavigationBar(
            selectedIndex: 0,
            onDestinationSelected: (_) {},
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.dashboard_outlined),
                selectedIcon: Icon(Icons.dashboard),
                label: 'Overview',
              ),
              NavigationDestination(
                icon: Icon(Icons.receipt_long_outlined),
                label: 'Transactions',
              ),
              NavigationDestination(
                icon: Icon(Icons.track_changes_outlined),
                label: 'Budget',
              ),
            ],
          ),
        ),
      ),
    );
    await expectLater(
      find.byType(NavigationBar),
      matchesGoldenFile('nav_bar_golden.png'),
    );
  });
}
