import 'package:arabic_kit/arabic_kit.dart';
import 'package:test/test.dart';

void main() {
  group('ArabicDigits.toWestern', () {
    test('converts every Arabic-Indic digit', () {
      expect(ArabicDigits.toWestern('٠١٢٣٤٥٦٧٨٩'), '0123456789');
    });

    test('leaves Western digits and letters untouched', () {
      expect(ArabicDigits.toWestern('abc 123'), 'abc 123');
    });

    test('keeps Arabic letters and punctuation', () {
      expect(ArabicDigits.toWestern('السعر ١٢٣ جنيه!'), 'السعر 123 جنيه!');
    });

    test('handles a string that mixes both digit sets', () {
      expect(ArabicDigits.toWestern('١2٣4'), '1234');
    });

    test('returns an empty string for empty input', () {
      expect(ArabicDigits.toWestern(''), '');
    });

    test('preserves characters outside the basic plane', () {
      expect(ArabicDigits.toWestern('🚀 ١'), '🚀 1');
    });
  });

  group('ArabicDigits.toArabic', () {
    test('converts every Western digit', () {
      expect(ArabicDigits.toArabic('0123456789'), '٠١٢٣٤٥٦٧٨٩');
    });

    test('leaves Arabic letters untouched', () {
      expect(ArabicDigits.toArabic('مرحبا'), 'مرحبا');
    });

    test('converts digits inside mixed text', () {
      expect(ArabicDigits.toArabic('2026 سنة'), '٢٠٢٦ سنة');
    });

    test('returns an empty string for empty input', () {
      expect(ArabicDigits.toArabic(''), '');
    });

    test('round trips with toWestern', () {
      const String input = '٠١٢٣٤٥٦٧٨٩';
      expect(ArabicDigits.toArabic(ArabicDigits.toWestern(input)), input);
    });
  });

  group('ArabicDigits.isArabicIndic and isWestern', () {
    test('recognises Arabic-Indic digits', () {
      expect(ArabicDigits.isArabicIndic('٥'), isTrue);
      expect(ArabicDigits.isArabicIndic('٩'), isTrue);
    });

    test('rejects Western digits, empty strings and longer strings', () {
      expect(ArabicDigits.isArabicIndic('5'), isFalse);
      expect(ArabicDigits.isArabicIndic(''), isFalse);
      expect(ArabicDigits.isArabicIndic('٥٥'), isFalse);
    });

    test('rejects Eastern Arabic-Indic digits', () {
      expect(ArabicDigits.isArabicIndic('۵'), isFalse);
    });

    test('recognises Western digits', () {
      expect(ArabicDigits.isWestern('5'), isTrue);
      expect(ArabicDigits.isWestern('٥'), isFalse);
      expect(ArabicDigits.isWestern(''), isFalse);
      expect(ArabicDigits.isWestern('55'), isFalse);
    });
  });

  group('ArabicDigits.parse', () {
    test('parses Arabic-Indic digits', () {
      expect(ArabicDigits.parse('١٢٣'), 123);
      expect(ArabicDigits.tryParse('١٢٣'), 123);
    });

    test('parses mixed digit strings', () {
      expect(ArabicDigits.tryParse('١2٣4'), 1234);
    });

    test('parses negative numbers', () {
      expect(ArabicDigits.tryParse('-١٢٣'), -123);
    });

    test('ignores Arabic and Western thousands separators', () {
      expect(ArabicDigits.tryParse('١٬٢٣٤٬٥٦٧'), 1234567);
      expect(ArabicDigits.tryParse('1,234'), 1234);
    });

    test('ignores surrounding whitespace', () {
      expect(ArabicDigits.tryParse('  ٤٢ '), 42);
    });

    test('returns null for text that is not a number', () {
      expect(ArabicDigits.tryParse('abc'), isNull);
      expect(ArabicDigits.tryParse('١٢٣abc'), isNull);
      expect(ArabicDigits.tryParse('١٢٫٥'), isNull);
    });

    test('returns null for an empty string', () {
      expect(ArabicDigits.tryParse(''), isNull);
    });

    test('parse throws a FormatException on invalid input', () {
      expect(() => ArabicDigits.parse('abc'), throwsFormatException);
      expect(() => ArabicDigits.parse(''), throwsFormatException);
    });

    test('parse returns the value for valid input', () {
      expect(ArabicDigits.parse('٧٧'), 77);
    });
  });

  group('ArabicDigits.parseDouble', () {
    test('parses the Arabic decimal separator', () {
      expect(ArabicDigits.tryParseDouble('١٢٫٥'), 12.5);
    });

    test('parses the Western decimal separator', () {
      expect(ArabicDigits.tryParseDouble('12.5'), 12.5);
      expect(ArabicDigits.tryParseDouble('١٢.٥'), 12.5);
    });

    test('parses whole numbers as doubles', () {
      expect(ArabicDigits.tryParseDouble('١٢٥'), 125.0);
    });

    test('returns null for invalid input', () {
      expect(ArabicDigits.tryParseDouble(''), isNull);
      expect(ArabicDigits.tryParseDouble('١٢٫٥٫٥'), isNull);
    });

    test('parseDouble throws a FormatException on invalid input', () {
      expect(() => ArabicDigits.parseDouble('abc'), throwsFormatException);
      expect(ArabicDigits.parseDouble('٢٫٥'), 2.5);
    });
  });

  group('ArabicDigits.format', () {
    test('groups thousands with the Arabic separator', () {
      expect(ArabicDigits.format(1234567), '١٬٢٣٤٬٥٦٧');
    });

    test('does not group numbers of three digits or fewer', () {
      expect(ArabicDigits.format(999), '٩٩٩');
      expect(ArabicDigits.format(1000), '١٬٠٠٠');
    });

    test('formats zero', () {
      expect(ArabicDigits.format(0), '٠');
    });

    test('formats negative numbers', () {
      expect(ArabicDigits.format(-1234), '-١٬٢٣٤');
    });

    test('keeps the decimal part of a double', () {
      expect(ArabicDigits.format(1234.5), '١٬٢٣٤٫٥');
      expect(ArabicDigits.format(0.5), '٠٫٥');
      expect(ArabicDigits.format(3.0), '٣٫٠');
    });

    test('rounds to fractionDigits', () {
      expect(ArabicDigits.format(3.14159, fractionDigits: 2), '٣٫١٤');
      expect(ArabicDigits.format(1234.6, fractionDigits: 0), '١٬٢٣٥');
    });

    test('formats with Western digits when asked', () {
      expect(ArabicDigits.format(1234, arabicDigits: false), '1٬234');
    });

    test('accepts custom separators', () {
      expect(
        ArabicDigits.format(
          1234.5,
          arabicDigits: false,
          groupSeparator: ',',
          decimalSeparator: '.',
        ),
        '1,234.5',
      );
    });

    test('can turn grouping off', () {
      expect(ArabicDigits.format(1234567, groupThousands: false), '١٢٣٤٥٦٧');
    });

    test('expands large doubles instead of using an exponent', () {
      final String formatted = ArabicDigits.format(1e21, arabicDigits: false);
      expect(formatted.contains('e'), isFalse);
      expect(formatted.startsWith('1'), isTrue);
    });

    test('expands small doubles instead of using an exponent', () {
      expect(
        ArabicDigits.format(1e-7, arabicDigits: false, decimalSeparator: '.'),
        '0.0000001',
      );
    });

    test('throws on non-finite values', () {
      expect(() => ArabicDigits.format(double.infinity), throwsArgumentError);
      expect(() => ArabicDigits.format(double.nan), throwsArgumentError);
    });

    test('throws on a negative fractionDigits', () {
      expect(
        () => ArabicDigits.format(1, fractionDigits: -1),
        throwsArgumentError,
      );
    });
  });
}
