import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ant_budget/core/theme/app_palette.dart';
import 'package:ant_budget/core/theme/app_theme.dart';

/// In dark mode the active tab must be obvious without relying on the
/// indicator alone. Light mode keeps the stock Material states.
void main() {
  test('dark navigation marks the selected tab', () {
    final theme = AppTheme.dark();
    final nav = theme.navigationBarTheme;
    final iconTheme = nav.iconTheme!;
    final labelStyle = nav.labelTextStyle!;

    final selected = iconTheme.resolve(const {WidgetState.selected})!;
    final unselected = iconTheme.resolve(const <WidgetState>{})!;
    final selectedLabel = labelStyle.resolve(const {WidgetState.selected})!;
    final unselectedLabel = labelStyle.resolve(const <WidgetState>{})!;

    expect(selected.color, AppPalette.dark.accent);
    expect(unselected.color, AppPalette.dark.muted);
    expect(selectedLabel.color, AppPalette.dark.accent);
    expect(unselectedLabel.color, AppPalette.dark.muted);
    expect(selectedLabel.fontWeight, FontWeight.w700);
    expect(nav.indicatorColor, AppPalette.dark.raised);
  });

  test('light navigation keeps its original palette', () {
    final theme = AppTheme.light();
    final nav = theme.navigationBarTheme;

    expect(nav.indicatorColor, AppPalette.light.accent);
    expect(nav.iconTheme, isNull);
    expect(nav.labelTextStyle, isNull);
  });
}
