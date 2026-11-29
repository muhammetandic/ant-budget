import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ant_budget/l10n/l10n.dart';

Map<String, dynamic> _catalogue(String locale) =>
    json.decode(File('lib/l10n/src/app_$locale.arb').readAsStringSync())
        as Map<String, dynamic>;

/// Placeholders used by a message, independent of ARB metadata.
Set<String> _placeholders(Map<String, dynamic> catalogue, String key) =>
    RegExp(r'\{(\w+)\}')
        .allMatches(catalogue[key] as String)
        .map((match) => match.group(1)!)
        .toSet();

void main() {
  final en = lookupAppLocalizations(const Locale('en'));
  final tr = lookupAppLocalizations(const Locale('tr'));

  test('both shipped languages carry the whole catalogue', () {
    // Generated getters silently fall back to English. Reading both ARB files
    // catches a forgotten key or a changed placeholder in either language.
    final english = _catalogue('en');
    final turkish = _catalogue('tr');
    final keys = english.keys.where((key) => !key.startsWith('@'));

    expect(keys.where((key) => !turkish.containsKey(key)), isEmpty);
    expect(
      turkish.keys.where(
        (key) => !key.startsWith('@') && !english.containsKey(key),
      ),
      isEmpty,
    );
    for (final key in keys) {
      expect(
        _placeholders(turkish, key),
        _placeholders(english, key),
        reason: 'placeholder mismatch for $key',
      );
    }
  });

  test('placeholders survive translation', () {
    expect(en.fieldAmountWithSymbol('₺'), 'Amount (₺)');
    expect(tr.fieldAmountWithSymbol('₺'), 'Tutar (₺)');
    expect(en.budgetLeft('₺1,234.56'), '₺1,234.56 left');
    expect(tr.budgetLeft('₺1.234,56'), '₺1.234,56 kaldı');
  });

  test('category names are translated', () {
    expect(tr.categoryGroceries, 'Market');
    expect(en.categoryGroceries, 'Groceries');
  });
}
