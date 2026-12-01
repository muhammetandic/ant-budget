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
    if (!_looksLikeValidAmount(trimmed, currency.decimalDigits)) return null;

    final minorUnits = parseAmountToMinorUnits(
      trimmed,
      decimalDigits: currency.decimalDigits,
    );
    if (minorUnits == null) return null;
    return Money(minorUnits, currency);
  }

  /// Checks if [input] is structurally valid for [decimalDigits] fraction digits.
  ///
  /// The last dot/comma is the decimal separator when it is followed by no
  /// more than [decimalDigits] digits. Earlier separators of the same kind and
  /// all separators of the other kind must then group thousands in threes:
  /// `1.234.567,89` and `1,234,567.89` both pass, `1.2.3` does not.
  static bool _looksLikeValidAmount(String input, int decimalDigits) {
    // Reject letters, currency symbols and any other stray character.
    if (RegExp(r'[^0-9.,\s]').hasMatch(input)) return false;

    // Spaces are grouping separators; ignore them for the structural check.
    final compact = input.replaceAll(RegExp(r'\s'), '');
    if (compact.isEmpty) return false;

    final lastDot = compact.lastIndexOf('.');
    final lastComma = compact.lastIndexOf(',');
    final hasDot = lastDot >= 0;
    final hasComma = lastComma >= 0;

    String? decimalSeparator;
    if (hasDot && hasComma) {
      decimalSeparator = lastDot > lastComma ? '.' : ',';
    } else if (hasDot || hasComma) {
      final separator = hasDot ? '.' : ',';
      final trailingDigits = compact.length - (hasDot ? lastDot : lastComma) - 1;
      // A single separator followed by up to [decimalDigits] digits is a
      // decimal point. More digits means a thousands group (e.g. `1.234`).
      if (trailingDigits <= decimalDigits) decimalSeparator = separator;
    }

    var wholePart = compact;
    var fractionPart = '';
    if (decimalSeparator != null) {
      final decimalIndex = compact.lastIndexOf(decimalSeparator);
      wholePart = compact.substring(0, decimalIndex);
      fractionPart = compact.substring(decimalIndex + 1);
      if (wholePart.isEmpty && !compact.startsWith(decimalSeparator)) {
        return false;
      }
      // A separator of the same kind before the decimal cannot be grouping.
      if (wholePart.isNotEmpty && wholePart.contains(decimalSeparator)) {
        return false;
      }
      if (fractionPart.isNotEmpty &&
          (!RegExp(r'^\d+$').hasMatch(fractionPart) ||
              fractionPart.length > decimalDigits)) {
        return false;
      }
    }

    if (wholePart.isEmpty) return true;
    // Determine group separator: if decimalSeparator is known, the other is grouping.
    // If no decimalSeparator, detect from the separator present in wholePart.
    final groupSeparator = (decimalSeparator != null)
        ? (decimalSeparator == '.' ? ',' : '.')
        : (wholePart.contains(',') ? ',' : '.');
    if (!wholePart.contains(groupSeparator)) {
      return RegExp(r'^\d+$').hasMatch(wholePart);
    }
    final groups = wholePart.split(groupSeparator);
    if (!RegExp(r'^\d+$').hasMatch(groups.first)) return false;
    return groups.skip(1).every((group) => RegExp(r'^\d{3}$').hasMatch(group));
  }
}
