import 'package:arabic_kit/arabic_kit.dart';
import 'package:test/test.dart';

void main() {
  group('ArabicText.stripTashkeel', () {
    test('removes harakat and tanween', () {
      expect(ArabicText.stripTashkeel('مُحَمَّد'), 'محمد');
      expect(ArabicText.stripTashkeel('بَيْتٌ'), 'بيت');
    });

    test('removes the superscript alef', () {
      expect(ArabicText.stripTashkeel('هٰذا'), 'هذا');
    });

    test('returns an empty string when the input is only tashkeel', () {
      expect(ArabicText.stripTashkeel('\u064E\u064F\u0650\u0651\u0652'), '');
    });

    test('leaves undiacritised text alone', () {
      expect(ArabicText.stripTashkeel('مرحبا'), 'مرحبا');
      expect(ArabicText.stripTashkeel(''), '');
    });

    test('keeps digits and punctuation', () {
      expect(ArabicText.stripTashkeel('١٢٣،'), '١٢٣،');
    });
  });

  group('ArabicText.stripTatweel', () {
    test('removes the elongation character', () {
      expect(ArabicText.stripTatweel('مـــحمد'), 'محمد');
    });

    test('leaves other text alone', () {
      expect(ArabicText.stripTatweel('مرحبا'), 'مرحبا');
      expect(ArabicText.stripTatweel(''), '');
    });
  });

  group('ArabicText.stripDiacritics', () {
    test('removes tashkeel and tatweel together', () {
      expect(ArabicText.stripDiacritics('مُحَـمَّد'), 'محمد');
    });

    test('leaves Latin text alone', () {
      expect(ArabicText.stripDiacritics('Hello, world'), 'Hello, world');
    });
  });

  group('ArabicText letter normalisation', () {
    test('unifies alef forms', () {
      expect(
        ArabicText.normalizeAlef('أحمد إبراهيم آمنة ٱلله'),
        'احمد ابراهيم امنة الله',
      );
    });

    test('unifies alef maqsura into ya', () {
      expect(ArabicText.normalizeYa('على مصطفى'), 'علي مصطفي');
    });

    test('unifies ta marbuta into ha', () {
      expect(ArabicText.normalizeTaMarbuta('مدرسة جامعة'), 'مدرسه جامعه');
    });

    test('normalize applies every rule', () {
      expect(ArabicText.normalize('مَدْرَسَةٌ'), 'مدرسه');
      expect(ArabicText.normalize('أُسْتَاذٌ'), 'استاذ');
    });

    test('normalize is idempotent', () {
      const String input = 'مَدْرَسَةٌ فِي القَاهِرَة';
      expect(
        ArabicText.normalize(ArabicText.normalize(input)),
        ArabicText.normalize(input),
      );
    });

    test('normalize leaves Arabic-Indic digits alone', () {
      expect(ArabicText.normalize('صفحة ٢٥'), 'صفحه ٢٥');
    });

    test('normalize handles an empty string', () {
      expect(ArabicText.normalize(''), '');
    });
  });

  group('ArabicText detection', () {
    test('isArabicLetter recognises Arabic letters only', () {
      expect(ArabicText.isArabicLetter(0x0627), isTrue);
      expect(ArabicText.isArabicLetter(0x0629), isTrue);
      expect(ArabicText.isArabicLetter(0x61), isFalse);
      expect(ArabicText.isArabicLetter(0x0660), isFalse);
    });

    test('containsArabic finds Arabic letters in mixed text', () {
      expect(ArabicText.containsArabic('مرحبا'), isTrue);
      expect(ArabicText.containsArabic('Hello مرحبا'), isTrue);
      expect(ArabicText.containsArabic('Hello'), isFalse);
      expect(ArabicText.containsArabic('١٢٣'), isFalse);
      expect(ArabicText.containsArabic(''), isFalse);
    });

    test('arabicRatio reports the share of Arabic letters', () {
      expect(ArabicText.arabicRatio('مرحبا'), 1.0);
      expect(ArabicText.arabicRatio('Hello'), 0.0);
      expect(ArabicText.arabicRatio('مرحبا Hello'), 0.5);
    });

    test('arabicRatio ignores digits, punctuation and diacritics', () {
      expect(ArabicText.arabicRatio('مرحبا 2026!'), 1.0);
      expect(ArabicText.arabicRatio('١٢٣٤٥'), 0.0);
      expect(ArabicText.arabicRatio(''), 0.0);
      expect(ArabicText.arabicRatio('\u064E\u064F\u0650'), 0.0);
    });

    test('isMostlyArabic accepts mostly Arabic text', () {
      expect(ArabicText.isMostlyArabic('مرحبا بالعالم'), isTrue);
      expect(ArabicText.isMostlyArabic('مرحبا Hello'), isTrue);
    });

    test('isMostlyArabic rejects text that is mostly not Arabic', () {
      expect(ArabicText.isMostlyArabic('Hello world'), isFalse);
      expect(ArabicText.isMostlyArabic('مرحبا Hello', threshold: 0.6), isFalse);
    });

    test('isMostlyArabic rejects strings without letters', () {
      expect(ArabicText.isMostlyArabic(''), isFalse);
      expect(ArabicText.isMostlyArabic('12345'), isFalse);
      expect(ArabicText.isMostlyArabic('\u064E\u064F\u0650'), isFalse);
    });

    test('isMostlyArabic validates the threshold', () {
      expect(
        () => ArabicText.isMostlyArabic('مرحبا', threshold: 1.5),
        throwsArgumentError,
      );
    });
  });
}
