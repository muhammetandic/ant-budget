import 'package:material_ui/material_ui.dart';
import 'package:ant_budget/core/theme/app_palette.dart';

/// Central definition of the app's look and feel.
///
/// Screens read colours from the theme (or from [AppPalette] through
/// `context.designPalette`), so a brand change only ever touches these files.
abstract final class AppTheme {
  /// Brand colour the underlying Material 3 palette is derived from.
  static const Color seedColor = Color(0xFF385F40);

  /// Light [ThemeData].
  static ThemeData light() => _build(Brightness.light);

  /// Dark [ThemeData].
  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final palette = brightness == Brightness.dark
        ? AppPalette.dark
        : AppPalette.light;
    final scheme =
        ColorScheme.fromSeed(
          seedColor: seedColor,
          brightness: brightness,
        ).copyWith(
          surface: palette.surface,
          onSurface: palette.text,
          onSurfaceVariant: palette.muted,
          surfaceTint: Colors.transparent,
          surfaceContainerLow: palette.surface,
          surfaceContainer: palette.raised,
          surfaceContainerHigh: palette.raised,
          surfaceContainerHighest: palette.line,
          outline: palette.line,
          outlineVariant: palette.line,
          primary: brightness == Brightness.dark ? palette.accent : seedColor,
          onPrimary: brightness == Brightness.dark
              ? palette.accentInk
              : Colors.white,
          secondary: palette.positive,
          error: palette.negative,
        );

    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: palette.background,
      extensions: <ThemeExtension<dynamic>>[palette],
      appBarTheme: AppBarTheme(
        centerTitle: false,
        backgroundColor: palette.background,
        foregroundColor: palette.text,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      cardTheme: CardThemeData(
        color: palette.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: palette.line),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: palette.accent,
        foregroundColor: palette.accentInk,
        extendedTextStyle: const TextStyle(fontWeight: FontWeight.w700),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: palette.surface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: brightness == Brightness.dark
            ? palette.raised
            : palette.accent,
        // Light theme already reads well; only dark needs explicit states.
        iconTheme: brightness == Brightness.dark
            ? WidgetStateProperty.resolveWith<IconThemeData?>((states) {
                final selected = states.contains(WidgetState.selected);
                return IconThemeData(
                  color: selected ? scheme.primary : palette.muted,
                  size: 24,
                );
              })
            : null,
        labelTextStyle: brightness == Brightness.dark
            ? WidgetStateProperty.resolveWith<TextStyle?>((states) {
                final selected = states.contains(WidgetState.selected);
                return TextStyle(
                  fontSize: 11,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected ? scheme.primary : palette.muted,
                );
              })
            : null,
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
        isDense: true,
        filled: true,
        fillColor: palette.raised,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: palette.accent,
          foregroundColor: palette.accentInk,
          padding: const EdgeInsets.symmetric(vertical: 14),
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: palette.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: palette.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: palette.line),
        ),
      ),
    );

    final textTheme = base.textTheme.apply(
      bodyColor: palette.text,
      displayColor: palette.text,
    );
    return base.copyWith(
      textTheme: textTheme.copyWith(
        titleLarge: textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w700,
          letterSpacing: -0.6,
        ),
        titleMedium: textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
