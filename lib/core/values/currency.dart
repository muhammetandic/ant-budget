/// The only currency supported by the app: Turkish Lira (TRY).
///
/// All amounts are stored and displayed in TRY. No conversion, no detection,
/// no multi-currency logic.
enum Currency {
  turkishLira(
    code: 'TRY',
    symbol: '₺',
    aliases: ['₺', 'tl', 'try', 'türk lirası'],
    decimalDigits: 2,
  );

  const Currency({
    required this.code,
    required this.symbol,
    required this.aliases,
    required this.decimalDigits,
  });

  /// ISO-4217 alphabetic code: `TRY`.
  final String code;

  /// The currency symbol: `₺`.
  final String symbol;

  /// Lowercase tokens that identify this currency inside OCR text.
  final List<String> aliases;

  /// Number of decimal digits used for minor units (always 2 for TRY).
  final int decimalDigits;

  /// The single supported currency.
  static const Currency only = Currency.turkishLira;
}