import 'package:ant_budget/features/receipt_scan/domain/parsing/ascii_folding.dart';

/// The spellings OCR produces for the chains common on Turkish receipts.
///
/// Thermal prints and ML Kit mangle the logos around the shop word itself:
/// `ŞOK` arrives as `SOK` or `SSUK`, `BİM` loses its dot, `A101` mixes its
/// `O`s and `0`s. Picking the first word cannot repair a corruption *inside*
/// that word, so the curated catalogue restores the brand spelling. A shop that
/// is not listed is returned untouched, and the review form stays editable.
abstract final class MerchantBrands {
  /// Keyed by the [AsciiFolding]-folded word, so `BİM` and `BIM` share a key.
  static const Map<String, String> _canonicalByFolded = {
    'sok': 'ŞOK',
    'ssuk': 'ŞOK',
    'ssok': 'ŞOK',
    'bim': 'BİM',
    'a101': 'A101',
    'a1o1': 'A101',
    'a1ol': 'A101',
    'a10l': 'A101',
    'aio1': 'A101',
    'migros': 'MİGROS',
    'carrefour': 'CARREFOUR',
    'carrefoursa': 'CARREFOURSA',
    'waikiki': 'LC WAIKIKI',
    'defacto': 'DEFACTO',
    'koton': 'KOTON',
    'mavi': 'MAVI',
    'boyner': 'BOYNER',
    'ykm': 'YKM',
    'markafoni': 'MARKAFONI',
    'hepsiburada': 'HEPSIBURADA',
    'trendyol': 'TRENDYOL',
    'n11': 'N11',
    'gittigidiyor': 'GİTTİGİDİYOR',
    'amazon': 'AMAZON',
    'ikea': 'IKEA',
    'teknosa': 'TEKNOSA',
    'mediamarkt': 'MEDIAMARKT',
    'vestel': 'VESTEL',
    'beko': 'BEKO',
    'arcelik': 'ARÇELİK',
    'toshiba': 'TOSHIBA',
    'samsung': 'SAMSUNG',
    'lg': 'LG',
    'philips': 'PHILIPS',
    'bosch': 'BOSCH',
    'siemens': 'SIEMENS',
    'elektro': 'ELEKTRO',
    'vatan': 'VATAN',
    'bilezikci': 'BİLEZİKÇİ',
    'altinyildiz': 'ALTINYILDIZ',
    'sahibinden': 'ŞAHİBİNDEN',
    'arabam': 'ARABAM',
    'sahibindencom': 'ŞAHİBİNDEN',
  };

  /// Multi-word chains keyed by the folded concatenation of their tokens.
  /// E.g. "LC WAIKIKI" -> "lcwaikiki"
  static const Map<String, String> _multiWordChains = {
    'lcwaikiki': 'LC WAIKIKI',
    'defacto': 'DEFACTO',
    'koton': 'KOTON',
    'mavi': 'MAVI',
    'boyner': 'BOYNER',
    'ykm': 'YKM',
    'markafoni': 'MARKAFONI',
    'hepsiburada': 'HEPSIBURADA',
    'trendyol': 'TRENDYOL',
    'n11': 'N11',
    'gittigidiyor': 'GİTTİGİDİYOR',
    'amazon': 'AMAZON',
    'ikea': 'IKEA',
    'teknosa': 'TEKNOSA',
    'mediamarkt': 'MEDIAMARKT',
    'vestel': 'VESTEL',
    'beko': 'BEKO',
    'arcelik': 'ARÇELİK',
    'toshiba': 'TOSHIBA',
    'samsung': 'SAMSUNG',
    'lg': 'LG',
    'philips': 'PHILIPS',
    'bosch': 'BOSCH',
    'siemens': 'SIEMENS',
    'elektro': 'ELEKTRO',
    'vatan': 'VATAN',
    'bilezikci': 'BİLEZİKÇİ',
    'altinyildiz': 'ALTINYILDIZ',
    'sahibinden': 'ŞAHİBİNDEN',
    'arabam': 'ARABAM',
    'sahibindencom': 'ŞAHİBİNDEN',
  };

  /// The catalogue's spelling of [word], or `null` when the chain is unknown.
  static String? canonicalOf(String word) =>
      _canonicalByFolded[AsciiFolding.fold(word)];

  /// Checks if a sequence of tokens forms a known multi-word chain.
  static String? canonicalOfMultiWord(List<String> tokens) {
    // Check 2-word combinations
    for (var i = 0; i < tokens.length - 1; i++) {
      final combined = '${tokens[i]}${tokens[i + 1]}';
      final folded = AsciiFolding.fold(combined);
      if (_multiWordChains.containsKey(folded)) {
        return _multiWordChains[folded];
      }
    }
    // Check 3-word combinations (for longer chain names)
    for (var i = 0; i < tokens.length - 2; i++) {
      final combined = '${tokens[i]}${tokens[i + 1]}${tokens[i + 2]}';
      final folded = AsciiFolding.fold(combined);
      if (_multiWordChains.containsKey(folded)) {
        return _multiWordChains[folded];
      }
    }
    return null;
  }

  /// [word] with a known chain's spelling restored, or [word] unchanged.
  static String correct(String word) => canonicalOf(word) ?? word;
}