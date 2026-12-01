import 'package:ant_budget/core/values/currency.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Currency', () {
    test('only supports Turkish Lira', () {
      expect(Currency.only.code, 'TRY');
      expect(Currency.only.symbol, '₺');
      expect(Currency.only.decimalDigits, 2);
      expect(Currency.only.aliases, contains('tl'));
      expect(Currency.only.aliases, contains('try'));
      expect(Currency.only.aliases, contains('₺'));
    });

    test('turkishLira is the only value', () {
      expect(Currency.values.length, 1);
      expect(Currency.values.first, Currency.turkishLira);
    });
  });
}