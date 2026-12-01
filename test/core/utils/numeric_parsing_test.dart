import 'package:flutter_test/flutter_test.dart';
import 'package:ant_budget/core/utils/numeric_parsing.dart';

void main() {
  group('parseAmountToMinorUnits', () {
    test('parses dot decimals', () {
      expect(parseAmountToMinorUnits('1234.56'), 123456);
    });

    test('parses comma decimals', () {
      expect(parseAmountToMinorUnits('45,50'), 4550);
    });

    test('parses leading dot and comma decimals without leading zero', () {
      expect(parseAmountToMinorUnits('.50'), 50);
      expect(parseAmountToMinorUnits(',50'), 50);
      expect(parseAmountToMinorUnits('.5'), 50);
      expect(parseAmountToMinorUnits(',5'), 50);
      expect(parseAmountToMinorUnits('...50'), 50);
    });

    test('treats dot as grouping and comma as decimal', () {
      expect(parseAmountToMinorUnits('1.234,56'), 123456);
    });

    test('treats comma as grouping and dot as decimal', () {
      expect(parseAmountToMinorUnits('1,234.56'), 123456);
    });

    test('rejects malformed grouping instead of silently misreading it', () {
      expect(parseAmountToMinorUnits('12.34.56'), isNull);
      expect(parseAmountToMinorUnits('1.2.3'), isNull);
      expect(parseAmountToMinorUnits('1.234.567,89'), 123456789);
    });

    test('returns null for non numeric text', () {
      expect(parseAmountToMinorUnits('Total'), isNull);
    });
  });
}
