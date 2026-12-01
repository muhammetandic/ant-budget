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

  /// Checks if [input] contains only valid monetary characters.
  ///
  /// Allows: digits (0-9), decimal separators (.,), grouping separators (., space),
  /// but rejects letters and other symbols. Does not validate structure
  /// (e.g. "1.2.3" passes here but will fail in the parser).
  static bool _looksLikeValidAmount(String input) {
    // Allow digits, comma, dot, and thin space (common grouping separator).
    // Reject any other character (letters, currency symbols, etc.).
    return !RegExp(r'[^0-9.,\s]').hasMatch(input);
  }
}
