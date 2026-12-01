import 'package:flutter_test/flutter_test.dart';
import 'package:ant_budget/core/utils/money_formatter.dart';
import 'package:ant_budget/core/values/currency.dart';
import 'package:ant_budget/core/values/money.dart';

void main() {
  group('MoneyFormatter', () {
    test(
      'groups thousands and keeps the dot as decimal separator in English',
      () {
        expect(
          MoneyFormatter.format(Money.fromMajorUnits(1234.56, Currency.only)),
          '₺1,234.56',
        );
      },
    );

    test('swaps the separators for Turkish', () {
      expect(
        MoneyFormatter.format(
          Money.fromMajorUnits(1234.56, Currency.only),
          languageCode: 'tr',
        ),
        '₺1.234,56',
      );
    });

    test('prints the sign before the symbol', () {
      const amount = Money(-5050, Currency.only);
      expect(MoneyFormatter.format(amount), '-₺50.50');
      expect(MoneyFormatter.format(amount, languageCode: 'tr'), '-₺50,50');
    });

    test('falls back to English for an unmodelled language', () {
      expect(
        MoneyFormatter.format(
          Money.fromMajorUnits(1234.56, Currency.only),
          languageCode: 'de',
        ),
        '₺1,234.56',
      );
    });

    test('omits the symbol when asked to', () {
      expect(
        MoneyFormatter.format(
          Money.fromMajorUnits(1000, Currency.only),
          withSymbol: false,
          languageCode: 'tr',
        ),
        '1.000,00',
      );
    });

    test(
      'formatMinorUnits strips sign and formats negative amounts correctly',
      () {
        expect(
          MoneyFormatter.formatMinorUnits(-550, Currency.only, languageCode: 'en'),
          '5.50',
        );
        expect(
          MoneyFormatter.formatMinorUnits(-550, Currency.only, languageCode: 'tr'),
          '5,50',
        );
      },
    );
  });
}