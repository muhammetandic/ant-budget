import 'package:flutter/material.dart';

/// Preview palette shared by every redesigned screen.
///
/// Kept in a [ThemeExtension] so screens never hard-code colours: they read the
/// active palette through `context.designPalette`.
@immutable
final class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.background,
    required this.surface,
    required this.raised,
    required this.line,
    required this.text,
    required this.muted,
    required this.accent,
    required this.accentInk,
    required this.positive,
    required this.negative,
    required this.info,
  });

  static const AppPalette light = AppPalette(
    background: Color(0xFFF3F5EF),
    surface: Color(0xFFFFFFFF),
    raised: Color(0xFFF3F6F1),
    line: Color(0xFFE1E7DE),
    text: Color(0xFF1B2820),
    muted: Color(0xFF647267),
    accent: Color(0xFFD5EE9A),
    accentInk: Color(0xFF152017),
    positive: Color(0xFF39734E),
    negative: Color(0xFFAE5844),
    info: Color(0xFF657FC1),
  );

  static const AppPalette dark = AppPalette(
    background: Color(0xFF101512),
    surface: Color(0xFF191F1B),
    raised: Color(0xFF202722),
    line: Color(0xFF2B342E),
    text: Color(0xFFF0F3ED),
    muted: Color(0xFFB0BBB2),
    accent: Color(0xFFD5FA73),
    accentInk: Color(0xFF152017),
    positive: Color(0xFF9BD8B2),
    negative: Color(0xFFFF977C),
    info: Color(0xFF8AAFFF),
  );

  /// Page background.
  final Color background;

  /// Card / panel background.
  final Color surface;

  /// Raised control and icon-tile background.
  final Color raised;

  /// Hairline borders and dividers.
  final Color line;

  /// Primary text colour.
  final Color text;

  /// Secondary text colour.
  final Color muted;

  /// Lime call-to-action colour.
  final Color accent;

  /// Text colour on [accent].
  final Color accentInk;

  /// Income / healthy colour.
  final Color positive;

  /// Expense / over-budget colour.
  final Color negative;

  /// Neutral information colour.
  final Color info;

  @override
  AppPalette copyWith({
    Color? background,
    Color? surface,
    Color? raised,
    Color? line,
    Color? text,
    Color? muted,
    Color? accent,
    Color? accentInk,
    Color? positive,
    Color? negative,
    Color? info,
  }) =>
      AppPalette(
        background: background ?? this.background,
        surface: surface ?? this.surface,
        raised: raised ?? this.raised,
        line: line ?? this.line,
        text: text ?? this.text,
        muted: muted ?? this.muted,
        accent: accent ?? this.accent,
        accentInk: accentInk ?? this.accentInk,
        positive: positive ?? this.positive,
        negative: negative ?? this.negative,
        info: info ?? this.info,
      );

  @override
  AppPalette lerp(covariant AppPalette? other, double t) {
    if (other == null) return this;
    return AppPalette(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      raised: Color.lerp(raised, other.raised, t)!,
      line: Color.lerp(line, other.line, t)!,
      text: Color.lerp(text, other.text, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentInk: Color.lerp(accentInk, other.accentInk, t)!,
      positive: Color.lerp(positive, other.positive, t)!,
      negative: Color.lerp(negative, other.negative, t)!,
      info: Color.lerp(info, other.info, t)!,
    );
  }
}

/// Reads the preview palette, with a fallback for tests that build a plain
/// [MaterialApp] without the application theme.
extension AppPaletteBuildContext on BuildContext {
  AppPalette get designPalette {
    final theme = Theme.of(this);
    return theme.extension<AppPalette>() ??
        (theme.brightness == Brightness.dark
            ? AppPalette.dark
            : AppPalette.light);
  }
}
