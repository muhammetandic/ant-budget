import 'package:flutter_test/flutter_test.dart';
import 'package:ant_budget/core/values/year_month.dart';

void main() {
  group('YearMonth.current', () {
    test('uses the local calendar date at the start of a month', () {
      expect(YearMonth.current(DateTime(2026, 1, 1, 0, 30)), YearMonth(2026, 1));
    });

    test('uses the local calendar date at the end of a month', () {
      expect(
        YearMonth.current(DateTime(2026, 1, 31, 23, 59)),
        YearMonth(2026, 1),
      );
    });
  });
}
