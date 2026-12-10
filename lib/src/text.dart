/// Arabic text normalisation and detection helpers.
///
/// Search, sorting and comparison in Arabic apps usually need the text cleaned
/// first: diacritics (tashkeel) and the tatweel elongation character are
/// optional in writing, and the same word can be spelled with different alef,
/// ya or ta marbuta forms. [ArabicText] removes and unifies those variations.
library;

/// Strips optional marks from Arabic text and reports how Arabic it is.
///
/// ```dart
/// ArabicText.stripDiacritics('مُحَمَّد'); // 'محمد'
/// ArabicText.normalize('مَدْرَسَةٌ'); // 'مدرسه'
/// ArabicText.isMostlyArabic('مرحبا بالعالم'); // true
/// ```
class ArabicText {
  const ArabicText._();

  /// Whether [rune] is an Arabic diacritic (tashkeel) or Quranic mark.
  ///
  /// Covers the harakat and tanween (U+064B to U+065F), the superscript alef
  /// (U+0670), the Arabic honorific and Quranic annotation marks, and the
  /// combining marks of Arabic Extended-A. The tatweel `ـ` is not tashkeel;
  /// use [isTatweel] or [stripDiacritics] for it.
  static bool isTashkeel(int rune) {
    if (rune >= 0x0610 && rune <= 0x061A) {
      return true;
    }
    if (rune >= 0x064B && rune <= 0x065F) {
      return true;
    }
    if (rune == 0x0670) {
      return true;
    }
    if (rune >= 0x06D6 && rune <= 0x06DC) {
      return true;
    }
    if (rune >= 0x06DF && rune <= 0x06E4) {
      return true;
    }
    if (rune >= 0x06E7 && rune <= 0x06E8) {
      return true;
    }
    return rune >= 0x06EA && rune <= 0x06ED;
  }

  /// Whether [rune] is the tatweel elongation character `ـ` (U+0640).
  static bool isTatweel(int rune) => rune == 0x0640;

  /// Whether [rune] is a letter of the Arabic script.
  ///
  /// Covers the Arabic block, the supplement, Extended-A and the presentation
  /// forms. Arabic-Indic digits are not letters; see `ArabicDigits`.
  static bool isArabicLetter(int rune) {
    if (rune >= 0x0620 && rune <= 0x064A) {
      return true;
    }
    if (rune >= 0x066E && rune <= 0x06D3) {
      return true;
    }
    if (rune == 0x06D5 || rune == 0x06E5 || rune == 0x06E6) {
      return true;
    }
    if (rune >= 0x06EE && rune <= 0x06EF) {
      return true;
    }
    if (rune >= 0x06FA && rune <= 0x06FF) {
      return true;
    }
    if (rune >= 0x0750 && rune <= 0x077F) {
      return true;
    }
    if (rune >= 0x08A0 && rune <= 0x08FF) {
      return true;
    }
    if (rune >= 0xFB50 && rune <= 0xFDFF) {
      return true;
    }
    return rune >= 0xFE70 && rune <= 0xFEFC;
  }

  /// Removes tashkeel from [input], leaving every other character in place.
  ///
  /// A string made only of tashkeel becomes empty.
  static String stripTashkeel(String input) => _filter(input, isTashkeel);

  /// Removes the tatweel `ـ` used for letter elongation from [input].
  static String stripTatweel(String input) =>
      _filter(input, (int rune) => isTatweel(rune));

  /// Removes tashkeel and tatweel from [input].
  ///
  /// This is the form to compare or search on when spelling may vary.
  static String stripDiacritics(String input) =>
      _filter(input, (int rune) => isTashkeel(rune) || isTatweel(rune));

  /// Unifies the alef forms `أ`, `إ`, `آ` and `ٱ` into a bare `ا`.
  static String normalizeAlef(String input) =>
      input.replaceAll(RegExp('[\u0622\u0623\u0625\u0671]'), '\u0627');

  /// Unifies alef maqsura `ى` into ya `ي`.
  ///
  /// This changes the spelling of words such as `على` to `علي`, which is what
  /// Egyptian and most modern Arabic keyboards produce. It is intended for
  /// search keys and comparisons, not for display text.
  static String normalizeYa(String input) =>
      input.replaceAll('\u0649', '\u064A');

  /// Unifies ta marbuta `ة` into ha `ه`.
  ///
  /// Intended for search keys and comparisons, not for display text.
  static String normalizeTaMarbuta(String input) =>
      input.replaceAll('\u0629', '\u0647');

  /// Returns [input] as a comparison key: no tashkeel or tatweel, and unified
  /// alef, ya and ta marbuta.
  ///
  /// Arabic-Indic and Western digits are left untouched, so call
  /// `ArabicDigits.toWestern` first if digits should also compare equal.
  static String normalize(String input) =>
      normalizeTaMarbuta(normalizeYa(normalizeAlef(stripDiacritics(input))));

  /// The share of letters in [input] that are Arabic, from `0.0` to `1.0`.
  ///
  /// Only Arabic and Latin letters are counted, which covers the usual mix of
  /// Arabic text with English words, handles and URLs. Diacritics, digits,
  /// spaces and punctuation are ignored, so a string of only digits or only
  /// tashkeel has a ratio of `0.0`.
  static double arabicRatio(String input) {
    int arabic = 0;
    int latin = 0;
    for (final int rune in input.runes) {
      if (isArabicLetter(rune)) {
        arabic++;
      } else if (_isLatinLetter(rune)) {
        latin++;
      }
    }
    final int total = arabic + latin;
    if (total == 0) {
      return 0;
    }
    return arabic / total;
  }

  /// Whether [input] reads as Arabic: at least one Arabic letter and a
  /// [arabicRatio] of at least [threshold].
  ///
  /// An empty string, a string with no letters, and a string of only tashkeel
  /// all return `false`.
  static bool isMostlyArabic(String input, {double threshold = 0.5}) {
    if (threshold < 0 || threshold > 1) {
      throw ArgumentError.value(
        threshold,
        'threshold',
        'must be between 0 and 1',
      );
    }
    return containsArabic(input) && arabicRatio(input) >= threshold;
  }

  /// Whether [input] contains at least one Arabic letter.
  static bool containsArabic(String input) => input.runes.any(isArabicLetter);

  static bool _isLatinLetter(int rune) {
    if (rune >= 0x41 && rune <= 0x5A) {
      return true;
    }
    if (rune >= 0x61 && rune <= 0x7A) {
      return true;
    }
    return rune >= 0x00C0 && rune <= 0x024F;
  }

  static String _filter(String input, bool Function(int rune) remove) {
    final StringBuffer buffer = StringBuffer();
    for (final int rune in input.runes) {
      if (!remove(rune)) {
        buffer.writeCharCode(rune);
      }
    }
    return buffer.toString();
  }
}
