import 'package:flutter_test/flutter_test.dart';
import 'package:ant_budget/core/values/currency.dart';
import 'package:ant_budget/core/values/money.dart';

void main() {
  group('Money', () {
    test('adds amounts of the same currency', () {
      const left = Money(1250, Currency.only);
      const right = Money(750, Currency.only);
      expect((left + right).minorUnits, 2000);
    });

    test('fromMajorUnits rounds to the nearest minor unit', () {
      expect(
        Money.fromMajorUnits(12.345, Currency.only).minorUnits,
        1235,
      );
    });

    test('ratioTo is relative to the total', () {
      const part = Money(25, Currency.only);
      const whole = Money(100, Currency.only);
      expect(part.ratioTo(whole), 0.25);
    });
  });
}