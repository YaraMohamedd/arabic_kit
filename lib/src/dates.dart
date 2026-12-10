/// Arabic month names, weekday names, date formatting and relative phrases.
///
/// ```dart
/// ArabicDate.format(DateTime(2026, 12, 10)); // '10 ديسمبر 2026'
/// ArabicDate.relative(DateTime.now().subtract(const Duration(days: 1))); // 'أمس'
/// ```
library;

import 'digits.dart';

/// Which set of Gregorian month names to use.
///
/// Arabic has two common sets. [transliterated] is used in Egypt, the Gulf and
/// most of the Mashriq (`يناير`, `فبراير`, ...). [levantine] is used in the
/// Levant and Iraq (`كانون الثاني`, `شباط`, ...).
enum ArabicMonthStyle {
  /// `يناير`, `فبراير`, `مارس`, ... the form used in Egypt and the Gulf.
  transliterated,

  /// `كانون الثاني`, `شباط`, `آذار`, ... the form used in the Levant and Iraq.
  levantine,
}

/// Formats [DateTime] values in Arabic.
///
/// ```dart
/// ArabicDate.format(DateTime(2026, 12, 10)); // '10 ديسمبر 2026'
/// ArabicDate.format(DateTime(2026, 12, 10), arabicDigits: true); // '١٠ ديسمبر ٢٠٢٦'
/// ArabicDate.format(
///   DateTime(2026, 12, 10),
///   pattern: 'EEEE، d MMMM yyyy',
/// ); // 'الخميس، 10 ديسمبر 2026'
/// ```
class ArabicDate {
  const ArabicDate._();

  /// Gregorian month names in the transliterated style, January first.
  static const List<String> transliteratedMonths = <String>[
    'يناير',
    'فبراير',
    'مارس',
    'أبريل',
    'مايو',
    'يونيو',
    'يوليو',
    'أغسطس',
    'سبتمبر',
    'أكتوبر',
    'نوفمبر',
    'ديسمبر',
  ];

  /// Gregorian month names in the Levantine style, January first.
  static const List<String> levantineMonths = <String>[
    'كانون الثاني',
    'شباط',
    'آذار',
    'نيسان',
    'أيار',
    'حزيران',
    'تموز',
    'آب',
    'أيلول',
    'تشرين الأول',
    'تشرين الثاني',
    'كانون الأول',
  ];

  /// Weekday names, Monday first, matching `DateTime.monday` to `DateTime.sunday`.
  static const List<String> weekdays = <String>[
    'الاثنين',
    'الثلاثاء',
    'الأربعاء',
    'الخميس',
    'الجمعة',
    'السبت',
    'الأحد',
  ];

  /// The Arabic name of [month], where January is `1`.
  ///
  /// Throws a [RangeError] when [month] is outside `1` to `12`.
  static String monthName(
    int month, {
    ArabicMonthStyle style = ArabicMonthStyle.transliterated,
  }) {
    if (month < 1 || month > 12) {
      throw RangeError.range(month, 1, 12, 'month');
    }
    final List<String> names = switch (style) {
      ArabicMonthStyle.transliterated => transliteratedMonths,
      ArabicMonthStyle.levantine => levantineMonths,
    };
    return names[month - 1];
  }

  /// The Arabic name of [weekday], using the `DateTime` numbering where Monday
  /// is `1` and Sunday is `7`.
  ///
  /// Throws a [RangeError] when [weekday] is outside `1` to `7`.
  static String weekdayName(int weekday) {
    if (weekday < 1 || weekday > 7) {
      throw RangeError.range(weekday, 1, 7, 'weekday');
    }
    return weekdays[weekday - 1];
  }

  /// Formats [date] with [pattern].
  ///
  /// Supported tokens, replaced longest first:
  ///
  /// | Token  | Output                                   |
  /// |--------|------------------------------------------|
  /// | `yyyy` | four digit year, `2026`                  |
  /// | `yy`   | two digit year, `26`                     |
  /// | `MMMM` | full month name, `ديسمبر`                 |
  /// | `MMM`  | full month name (Arabic is not abbreviated) |
  /// | `MM`   | zero padded month, `12`                  |
  /// | `M`    | month number, `12`                       |
  /// | `dd`   | zero padded day, `10`                    |
  /// | `d`    | day of the month, `10`                   |
  /// | `EEEE` | weekday name, `الخميس`                    |
  /// | `EEE`  | weekday name (Arabic is not abbreviated)  |
  ///
  /// Any other character, including punctuation and Arabic commas, is copied
  /// as written. Set [arabicDigits] to print numbers in Arabic-Indic digits,
  /// and [monthStyle] to choose between the two month name sets.
  static String format(
    DateTime date, {
    String pattern = 'd MMMM yyyy',
    bool arabicDigits = false,
    ArabicMonthStyle monthStyle = ArabicMonthStyle.transliterated,
  }) {
    final StringBuffer buffer = StringBuffer();
    int index = 0;
    while (index < pattern.length) {
      String? token;
      for (final String candidate in _tokens) {
        if (pattern.startsWith(candidate, index)) {
          token = candidate;
          break;
        }
      }
      if (token == null) {
        buffer.write(pattern[index]);
        index += 1;
        continue;
      }
      buffer.write(_render(token, date, arabicDigits, monthStyle));
      index += token.length;
    }
    return buffer.toString();
  }

  /// A short phrase for [date] relative to [from], which defaults to now.
  ///
  /// The phrase is counted in calendar days, so a difference of a few hours
  /// across midnight is one day:
  ///
  /// ```dart
  /// ArabicDate.relative(today); // 'اليوم'
  /// ArabicDate.relative(yesterday); // 'أمس'
  /// ArabicDate.relative(tomorrow); // 'غدًا'
  /// ArabicDate.relative(inThreeDays); // 'بعد 3 أيام'
  /// ArabicDate.relative(threeDaysAgo); // 'قبل 3 أيام'
  /// ArabicDate.relative(inTwoDays); // 'بعد يومين'
  /// ```
  ///
  /// Set [arabicDigits] for `بعد ٣ أيام`. For dates further out than a few
  /// weeks, use [format] instead; this helper stays in days and does not switch
  /// to months or years.
  static String relative(
    DateTime date, {
    DateTime? from,
    bool arabicDigits = false,
  }) {
    final int days = _calendarDayDifference(date, from ?? DateTime.now());
    if (days == 0) {
      return 'اليوم';
    }
    if (days == -1) {
      return 'أمس';
    }
    if (days == 1) {
      return 'غدًا';
    }

    final int count = days.abs();
    final String prefix = days < 0 ? 'قبل' : 'بعد';
    if (count == 2) {
      return '$prefix يومين';
    }
    final String number =
        arabicDigits ? ArabicDigits.toArabic('$count') : '$count';
    final String unit = count <= 10 ? 'أيام' : 'يومًا';
    return '$prefix $number $unit';
  }

  static const List<String> _tokens = <String>[
    'yyyy',
    'MMMM',
    'EEEE',
    'MMM',
    'EEE',
    'yy',
    'MM',
    'dd',
    'M',
    'd',
  ];

  static String _render(
    String token,
    DateTime date,
    bool arabicDigits,
    ArabicMonthStyle monthStyle,
  ) {
    switch (token) {
      case 'yyyy':
        return _number(date.year.toString().padLeft(4, '0'), arabicDigits);
      case 'yy':
        return _number(
          (date.year % 100).toString().padLeft(2, '0'),
          arabicDigits,
        );
      case 'MMMM':
      case 'MMM':
        return monthName(date.month, style: monthStyle);
      case 'MM':
        return _number(date.month.toString().padLeft(2, '0'), arabicDigits);
      case 'M':
        return _number('${date.month}', arabicDigits);
      case 'dd':
        return _number(date.day.toString().padLeft(2, '0'), arabicDigits);
      case 'd':
        return _number('${date.day}', arabicDigits);
      case 'EEEE':
      case 'EEE':
        return weekdayName(date.weekday);
      default:
        return token;
    }
  }

  static String _number(String digits, bool arabicDigits) =>
      arabicDigits ? ArabicDigits.toArabic(digits) : digits;

  static int _calendarDayDifference(DateTime date, DateTime from) {
    final DateTime a = DateTime.utc(date.year, date.month, date.day);
    final DateTime b = DateTime.utc(from.year, from.month, from.day);
    return a.difference(b).inDays;
  }
}
