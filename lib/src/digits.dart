/// Conversion and formatting helpers for Arabic-Indic digits.
///
/// The Arabic-Indic digits are `٠١٢٣٤٥٦٧٨٩` (U+0660 to U+0669), the digits used
/// across most Arabic-speaking countries in print and in user interfaces. Code,
/// APIs and databases mostly use Western digits (`0123456789`), so Arabic apps
/// convert between the two constantly. [ArabicDigits] does that conversion,
/// parses either form, and formats numbers with Arabic separators.
library;

/// The ten Arabic-Indic digits, `٠` through `٩`, in order.
const String arabicIndicDigits = '٠١٢٣٤٥٦٧٨٩';

/// The ten Western digits, `0` through `9`, in order.
const String westernDigits = '0123456789';

/// The Arabic thousands separator `٬` (U+066C).
const String arabicThousandsSeparator = '\u066C';

/// The Arabic decimal separator `٫` (U+066B).
const String arabicDecimalSeparator = '\u066B';

/// Converts digits and formats numbers for Arabic text.
///
/// ```dart
/// ArabicDigits.toWestern('١٢٣'); // '123'
/// ArabicDigits.toArabic('2026'); // '٢٠٢٦'
/// ArabicDigits.format(1234567); // '١٬٢٣٤٬٥٦٧'
/// ArabicDigits.parse('١٬٢٣٤'); // 1234
/// ```
class ArabicDigits {
  const ArabicDigits._();

  /// Whether [character] is a single Arabic-Indic digit, `٠` through `٩`.
  ///
  /// Returns `false` for an empty string, for multi-character strings, and for
  /// Eastern Arabic-Indic (Persian) digits such as `۱`.
  static bool isArabicIndic(String character) {
    if (character.length != 1) {
      return false;
    }
    return _isArabicIndicUnit(character.codeUnitAt(0));
  }

  /// Whether [character] is a single Western digit, `0` through `9`.
  static bool isWestern(String character) {
    if (character.length != 1) {
      return false;
    }
    final int unit = character.codeUnitAt(0);
    return unit >= 0x30 && unit <= 0x39;
  }

  /// Replaces every Arabic-Indic digit in [input] with its Western equivalent.
  ///
  /// Every other character, including Western digits, Arabic letters,
  /// punctuation and emoji, is copied unchanged.
  static String toWestern(String input) => _mapRunes(
        input,
        (int rune) => _isArabicIndicUnit(rune) ? 0x30 + (rune - 0x0660) : rune,
      );

  /// Replaces every Western digit in [input] with its Arabic-Indic equivalent.
  ///
  /// Every other character, including Arabic-Indic digits, letters and
  /// punctuation, is copied unchanged.
  static String toArabic(String input) => _mapRunes(
        input,
        (int rune) =>
            rune >= 0x30 && rune <= 0x39 ? 0x0660 + (rune - 0x30) : rune,
      );

  /// Parses [input] as an integer, accepting Arabic-Indic or Western digits.
  ///
  /// Arabic and Western thousands separators, a leading `+` or `-`, and
  /// surrounding whitespace are accepted. Returns `null` when [input] does not
  /// hold a whole number, so it never throws on bad user input.
  static int? tryParse(String input) => int.tryParse(_prepareForParsing(input));

  /// Parses [input] as an integer, accepting Arabic-Indic or Western digits.
  ///
  /// Throws a [FormatException] when [input] is not a whole number.
  static int parse(String input) {
    final int? value = tryParse(input);
    if (value == null) {
      throw FormatException(
        'Not a valid integer in Arabic-Indic or Western digits',
        input,
      );
    }
    return value;
  }

  /// Parses [input] as a decimal number, accepting Arabic-Indic or Western
  /// digits and either decimal separator.
  ///
  /// Returns `null` when [input] is not a number.
  static double? tryParseDouble(String input) =>
      double.tryParse(_prepareForParsing(input));

  /// Parses [input] as a decimal number, accepting Arabic-Indic or Western
  /// digits and either decimal separator.
  ///
  /// Throws a [FormatException] when [input] is not a number.
  static double parseDouble(String input) {
    final double? value = tryParseDouble(input);
    if (value == null) {
      throw FormatException(
        'Not a valid number in Arabic-Indic or Western digits',
        input,
      );
    }
    return value;
  }

  /// Formats [value] with grouped thousands and an optional fixed number of
  /// decimal places.
  ///
  /// By default the result uses Arabic-Indic digits and the Arabic separators
  /// `٬` for groups and `٫` before the fraction. Pass `arabicDigits: false` for
  /// Western digits, and override [groupSeparator] and [decimalSeparator] to
  /// match a locale that uses `,` and `.`.
  ///
  /// The fraction is dropped for whole values, so `format(3)` gives `٣` and
  /// `format(3.0)` gives `٣٫٠`. Use [fractionDigits] to control rounding:
  /// `format(3.14159, fractionDigits: 2)` gives `٣٫١٤`.
  ///
  /// Throws an [ArgumentError] when [value] is infinite or not a number, or
  /// when [fractionDigits] is negative.
  static String format(
    num value, {
    int? fractionDigits,
    bool arabicDigits = true,
    bool groupThousands = true,
    String groupSeparator = arabicThousandsSeparator,
    String decimalSeparator = arabicDecimalSeparator,
  }) {
    if (fractionDigits != null && fractionDigits < 0) {
      throw ArgumentError.value(
        fractionDigits,
        'fractionDigits',
        'must not be negative',
      );
    }
    if (value is double && !value.isFinite) {
      throw ArgumentError.value(value, 'value', 'must be finite');
    }

    final bool negative = value < 0;
    final String plain = _plainString(value.abs(), fractionDigits);
    final List<String> parts = plain.split('.');
    String integerPart = parts[0];
    final String? fractionPart = parts.length > 1 ? parts[1] : null;

    if (groupThousands) {
      integerPart = _group(integerPart, groupSeparator);
    }

    final StringBuffer buffer = StringBuffer();
    if (negative) {
      buffer.write('-');
    }
    buffer.write(integerPart);
    if (fractionPart != null && fractionPart.isNotEmpty) {
      buffer.write(decimalSeparator);
      buffer.write(fractionPart);
    }

    final String result = buffer.toString();
    return arabicDigits ? toArabic(result) : result;
  }

  static bool _isArabicIndicUnit(int unit) => unit >= 0x0660 && unit <= 0x0669;

  static String _mapRunes(String input, int Function(int rune) transform) {
    final StringBuffer buffer = StringBuffer();
    for (final int rune in input.runes) {
      buffer.writeCharCode(transform(rune));
    }
    return buffer.toString();
  }

  static String _prepareForParsing(String input) => toWestern(input)
      .replaceAll(arabicThousandsSeparator, '')
      .replaceAll(',', '')
      .replaceAll(arabicDecimalSeparator, '.')
      .replaceAll('\u00A0', '')
      .replaceAll('\u200E', '')
      .replaceAll('\u200F', '')
      .trim();

  static String _plainString(num value, int? fractionDigits) {
    if (fractionDigits != null) {
      return value.toStringAsFixed(fractionDigits);
    }
    final String text = value.toString();
    if (text.contains('e') || text.contains('E')) {
      // Very large or very small magnitudes print in exponent form; expand them
      // so the result is plain digits that can be grouped.
      return _expandExponent(text);
    }
    return text;
  }

  static String _expandExponent(String text) {
    final RegExpMatch? match =
        RegExp(r'^(\d+)(?:\.(\d+))?[eE]([+-]?\d+)$').firstMatch(text);
    if (match == null) {
      return text;
    }
    final String integerPart = match.group(1)!;
    final String fractionPart = match.group(2) ?? '';
    final int exponent = int.parse(match.group(3)!);
    final String digits = integerPart + fractionPart;
    final int pointIndex = integerPart.length + exponent;

    final String expanded;
    if (pointIndex <= 0) {
      expanded = '0.${'0' * -pointIndex}$digits';
    } else if (pointIndex >= digits.length) {
      expanded = digits + '0' * (pointIndex - digits.length);
    } else {
      expanded =
          '${digits.substring(0, pointIndex)}.${digits.substring(pointIndex)}';
    }
    if (!expanded.contains('.')) {
      return expanded;
    }
    return expanded
        .replaceFirst(RegExp(r'0+$'), '')
        .replaceFirst(RegExp(r'\.$'), '');
  }

  static String _group(String digits, String separator) {
    if (digits.length <= 3) {
      return digits;
    }
    final StringBuffer buffer = StringBuffer();
    final int firstGroup = digits.length % 3;
    int index = 0;
    if (firstGroup > 0) {
      buffer.write(digits.substring(0, firstGroup));
      index = firstGroup;
    }
    while (index < digits.length) {
      if (buffer.isNotEmpty) {
        buffer.write(separator);
      }
      buffer.write(digits.substring(index, index + 3));
      index += 3;
    }
    return buffer.toString();
  }
}
