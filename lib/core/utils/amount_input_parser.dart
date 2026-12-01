import 'package:ant_budget/core/utils/numeric_parsing.dart';
import 'package:ant_budget/core/values/currency.dart';
import 'package:ant_budget/core/values/money.dart';

/// Turns what a user typed into a [Money] value.
///
/// Form fields are strings; converting them is a presentation concern, but the
/// number crunching is shared with OCR parsing through
/// [parseAmountToMinorUnits], so both paths accept `1.234,56` as well as
/// `1,234.56`.
abstract final class AmountInputParser {
  /// Parses [input], returning `null` when it is empty or not a valid
  /// non-negative amount.
  ///
  /// Unlike OCR parsing, this validates that the user's input contains only
  /// valid monetary characters (digits, decimal/grouping separators) to prevent
  /// silent acceptance of typos like "12abc" → ₺12,00.
  static Money? tryParse(String input, {required Currency currency}) {
    final trimmed = input.trim();
    if (trimmed.isEmpty) return null;
    if (trimmed.startsWith('-')) return null;

    // Validate character set: only digits, decimal/grouping separators allowed.
    // This rejects "12abc", "1.2.3.4", "1,2,3", etc. before parsing.
    if (!_looksLikeValidAmount(trimmed)) return null;

    final minorUnits = parseAmountToMinorUnits(
      trimmed,
      decimalDigits: currency.decimalDigits,
    );
    if (minorUnits == null) return null;
    return Money(minorUnits, currency);
  }

  /// Checks if [input] looks like a structurally valid monetary amount.
  ///
  /// Allows: digits (0-9), at most one decimal separator (.,), optional grouping
  /// separators (., space) before the decimal. Rejects letters, currency symbols,
  /// and structural issues like multiple decimal separators.
  static bool _looksLikeValidAmount(String input) {
    // Allow digits, comma, dot, and thin space (common grouping separator).
    // Reject any other character (letters, currency symbols, etc.).
    if (RegExp(r'[^0-9.,\s]').hasMatch(input)) return false;

    // Check for multiple decimal separators (e.g., "1.2.3" or "1,2,3").
    // Count commas and dots that are not used as grouping separators.
    // A decimal separator is followed by 1-2 digits at the end.
    // Grouping separators are followed by exactly 3 digits (or at start).
    // Simple heuristic: if there are both commas and dots, one must be the decimal.
    // For now, just reject more than one comma OR more than one dot.
    final commaCount = ','.allMatches(input).length;
    final dotCount = '.'.allMatches(input).length;
    if (commaCount > 1 || dotCount > 1) return false;

    return true;
  }
}
