/// High-performance digit and numeral normalizer for Arabic/English factory applications.
/// Supports standard Arabic-Indic (٠-٩) and Eastern Arabic-Indic / Persian (۰-۹) digits,
/// as well as the Arabic decimal separator (٫) and thousand separators (٬).
class NumberNormalizer {
  NumberNormalizer._();

  static const Map<String, String> _digitMap = {
    // Arabic-Indic (Mashriqi: Egypt, Levant, Gulf)
    '٠': '0',
    '١': '1',
    '٢': '2',
    '٣': '3',
    '٤': '4',
    '٥': '5',
    '٦': '6',
    '٧': '7',
    '٨': '8',
    '٩': '9',

    // Eastern Arabic-Indic / Persian
    '۰': '0',
    '۱': '1',
    '۲': '2',
    '۳': '3',
    '۴': '4',
    '۵': '5',
    '۶': '6',
    '۷': '7',
    '۸': '8',
    '۹': '9',
  };

  /// Normalizes any digit characters and decimal separators to standard ASCII.
  /// Converts Arabic-Indic/Persian digits to 0-9.
  /// Converts Arabic decimal separator (٫) or comma (,) to dot (.).
  /// Strips thousand separators (٬) and spaces.
  static String normalize(String? input) {
    if (input == null || input.isEmpty) return '';

    final buffer = StringBuffer();
    for (int i = 0; i < input.length; i++) {
      final char = input[i];
      if (_digitMap.containsKey(char)) {
        buffer.write(_digitMap[char]);
      } else if (char == '٫' || char == ',') {
        buffer.write('.');
      } else if (char == '٬') {
        // Drop Arabic thousand separator
        continue;
      } else {
        buffer.write(char);
      }
    }
    return buffer.toString().trim();
  }

  /// Normalizes and parses input string as a [double]. Returns null on failure.
  static double? tryParseDouble(String? input) {
    if (input == null) return null;
    final normalized = normalize(input).replaceAll(' ', '');
    if (normalized.isEmpty) return null;
    return double.tryParse(normalized);
  }

  /// Normalizes and parses input string as an [int]. Returns null on failure.
  static int? tryParseInt(String? input) {
    if (input == null) return null;
    final normalized = normalize(input).replaceAll(' ', '');
    if (normalized.isEmpty) return null;
    return int.tryParse(normalized);
  }

  /// Normalizes phone numbers by stripping whitespace, hyphens, and parentheses,
  /// translating digits to ASCII, and stripping leading Egyptian country code (+2 or 002) if present.
  static String normalizePhone(String? input) {
    if (input == null || input.isEmpty) return '';
    final normalizedDigits = normalize(input);
    // Remove formatting characters: dashes, slashes, parens
    var cleaned = normalizedDigits.replaceAll(RegExp(r'[\s\-\(\)\/\.]+'), '');

    // Strip leading Egyptian country code prefix: +2 or 002
    if (cleaned.startsWith('+20')) {
      cleaned = cleaned.substring(2); // keeps the 0: e.g. +2010... -> 010...
    } else if (cleaned.startsWith('+2')) {
      cleaned = cleaned.substring(2);
    } else if (cleaned.startsWith('0020')) {
      cleaned = cleaned.substring(3);
    } else if (cleaned.startsWith('002')) {
      cleaned = cleaned.substring(3);
    }

    return cleaned;
  }
}
