import 'package:flutter_test/flutter_test.dart';
import 'package:ant_budget/core/utils/amount_input_parser.dart';
import 'package:ant_budget/core/values/currency.dart';
import 'package:ant_budget/core/values/money.dart';

void main() {
  Money? parse(String input) =>
      AmountInputParser.tryParse(input, currency: Currency.only);

  group('AmountInputParser', () {
    test('accepts Turkish grouped amounts above one million', () {
      expect(parse('1.234.567,89')?.minorUnits, 123456789);
      expect(parse('1 234 567,89')?.minorUnits, 123456789);
    });

    test('accepts English grouped amounts above one million', () {
      expect(parse('1,234,567.89')?.minorUnits, 123456789);
    });

    test('accepts ungrouped and short decimal amounts', () {
      expect(parse('1234567,89')?.minorUnits, 123456789);
      expect(parse('45,50')?.minorUnits, 4550);
      expect(parse('.50')?.minorUnits, 50);
      expect(parse('1.234')?.minorUnits, 123400);
    });

    test('rejects malformed grouping and stray characters', () {
      expect(parse('1.2.3'), isNull);
      expect(parse('1,2,3'), isNull);
      expect(parse('12abc'), isNull);
      expect(parse('1.23.456'), isNull);
    });
  });
}
