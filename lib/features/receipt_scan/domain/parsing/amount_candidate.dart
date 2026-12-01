import 'package:ant_budget/core/utils/numeric_parsing.dart';
import 'package:ant_budget/features/receipt_scan/domain/parsing/amount_keywords.dart';
import 'package:ant_budget/features/receipt_scan/domain/parsing/amount_noise_filter.dart';
import 'package:ant_budget/features/receipt_scan/domain/parsing/ocr_parse_input.dart';

/// One number found on the receipt, with the context that scores it.
///
/// [hasDecimals] records whether the printed figure carried kuruş (`293,90`),
/// which is what separates a real price from a bare store number or an item
/// count (`8718`, `103`).
typedef AmountCandidate = ({
  int minorUnits,
  int lineIndex,
  int score,
  bool onTotalLine,
  bool onExcludedLine,
  bool hasDecimals,
});

/// Turns the raw OCR lines into [AmountCandidate]s.
///
/// The "evidence gathering" half of the parser: it walks the lines, decides
/// which of them can carry the total, and drops numbers that cannot be money
/// (that judgement lives in [AmountNoiseFilter]).
final class AmountCandidateCollector {
  const AmountCandidateCollector();

  static const int _totalKeywordScore = 1000;
  static const int _excludedPenalty = -1200;
  static const int _decimalBonus = 10;

  static const _noise = AmountNoiseFilter();

  List<AmountCandidate> collect(OcrParseInput input) {
    final totalLines = _totalAmountLines(input.lines);
    final candidates = <AmountCandidate>[];
    for (var index = 0; index < input.lines.length; index++) {
      final line = input.lines[index];
      final lowercase = line.toLowerCase();
      final isTotalLine = totalLines.contains(index);
      final isExcludedLine = OcrKeywordMatcher.containsAny(
        lowercase,
        AmountKeywords.excluded,
      );
      // A date, a clock or a `quantity x unit price` line holds no total.
      if (!isTotalLine && _noise.isNoisyLine(line)) continue;

      // Collect all number matches on this line first.
      final matches = AmountNoiseFilter.numberPattern.allMatches(line).toList();
      // Join adjacent tokens that form a spaced decimal: "350, 30" -> "350,30"
      final joinedMatches = _joinSpacedDecimals(line, matches);

      for (final match in joinedMatches) {
        final token = match.token;
        if (_noise.isNoiseToken(line, match.start, token, onTotalLine: isTotalLine)) continue;
        final minorUnits = parseAmountToMinorUnits(token);
        if (minorUnits == null) continue;
        final hasDecimals = token.contains('.') || token.contains(',');
        candidates.add((
          minorUnits: minorUnits,
          lineIndex: index,
          onTotalLine: isTotalLine,
          onExcludedLine: isExcludedLine,
          hasDecimals: hasDecimals,
          score: _scoreFor(
            lineIndex: index,
            isTotalLine: isTotalLine,
            isExcludedLine: isExcludedLine,
            hasDecimals: hasDecimals,
          ),
        ));
      }
    }
    return candidates;
  }

  /// Joins adjacent numeric tokens that form a spaced decimal separator.
  ///
  /// OCR sometimes splits `350, 30` into two tokens because of the space after
  /// the comma. This detects when a token ends with a decimal separator (`,`
  /// or `.`) and the next token starts with digits, and merges them.
  ///
  /// Constraints to avoid false positives (e.g., "Qty: 100, Price: 200"):
  /// 1. Gap between tokens must be only whitespace (no other characters).
  /// 2. First token must look like a price: 1-4 digits before the separator.
  /// 3. Second token must have exactly 1-2 digits (kuruş/cents).
  static List<_TokenMatch> _joinSpacedDecimals(
    String line,
    List<RegExpMatch> matches,
  ) {
    if (matches.length < 2) return matches.map((m) => _TokenMatch(m.start, m.end, m.group(0)!)).toList();

    final result = <_TokenMatch>[];
    var i = 0;
    while (i < matches.length) {
      final current = matches[i];
      final currentToken = current.group(0)!;

      // Check if current token ends with a decimal separator and next starts with digits
      if (i + 1 < matches.length &&
          (currentToken.endsWith(',') || currentToken.endsWith('.')) &&
          _isDigitsOnly(matches[i + 1].group(0)!)) {
        final next = matches[i + 1];
        final nextToken = next.group(0)!;

        // Constraint 1: gap between tokens must be only whitespace
        final gap = line.substring(current.end, next.start);
        if (!_isOnlyWhitespace(gap)) {
          result.add(_TokenMatch(current.start, current.end, currentToken));
          i++;
          continue;
        }

        // Constraint 2: first token should have 1-4 digits before separator
        final beforeSep = currentToken.substring(0, currentToken.length - 1);
        if (!_isDigitsOnly(beforeSep) || beforeSep.length > 4 || beforeSep.isEmpty) {
          result.add(_TokenMatch(current.start, current.end, currentToken));
          i++;
          continue;
        }

        // Constraint 3: second token should have 1-2 digits (cents/kuruş)
        if (nextToken.length < 1 || nextToken.length > 2) {
          result.add(_TokenMatch(current.start, current.end, currentToken));
          i++;
          continue;
        }

        // All constraints passed - merge the tokens
        final mergedToken = '$currentToken$nextToken';
        result.add(_TokenMatch(current.start, next.end, mergedToken));
        i += 2;
      } else {
        result.add(_TokenMatch(current.start, current.end, currentToken));
        i++;
      }
    }
    return result;
  }

  static bool _isDigitsOnly(String s) => RegExp(r'^\d+$').hasMatch(s);

  static bool _isOnlyWhitespace(String s) => RegExp(r'^\s*$').hasMatch(s);

  /// Line indexes whose number *is* the total.
  ///
  /// Handles both shapes a receipt uses: the amount on the same line as the
  /// label (`TOPLAM 56,05`) and the label on its own line, which happens on
  /// narrow thermal paper. The label-only shape is trusted only when the line
  /// underneath carries a decimal amount: `Toplam` followed by an item count
  /// (`: 103`) is a table cell, not the payable total.
  Set<int> _totalAmountLines(List<String> lines) {
    final result = <int>{};
    for (var index = 0; index < lines.length; index++) {
      final lowercase = lines[index].toLowerCase();
      if (!OcrKeywordMatcher.containsAny(lowercase, AmountKeywords.total)) {
        continue;
      }
      if (OcrKeywordMatcher.containsAny(lowercase, AmountKeywords.excluded)) {
        continue;
      }
      if (AmountNoiseFilter.numberPattern.hasMatch(lines[index])) {
        result.add(index);
      } else if (index + 1 < lines.length &&
          _noise.hasDecimalAmount(lines[index + 1])) {
        result.add(index + 1);
      }
    }
    return result;
  }

  int _scoreFor({
    required int lineIndex,
    required bool isTotalLine,
    required bool isExcludedLine,
    required bool hasDecimals,
  }) {
    var score = lineIndex;
    if (isTotalLine) score += _totalKeywordScore;
    if (isExcludedLine) score += _excludedPenalty;
    if (hasDecimals) score += _decimalBonus;
    return score;
  }
}

/// A lightweight token match (original or joined).
class _TokenMatch {
  const _TokenMatch(this.start, this.end, this.token);

  final int start;
  final int end;
  final String token;
}
