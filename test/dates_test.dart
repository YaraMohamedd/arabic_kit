import 'package:arabic_kit/arabic_kit.dart';
import 'package:test/test.dart';

void main() {
  group('ArabicDate.monthName', () {
    test('returns the transliterated names by default', () {
      expect(ArabicDate.monthName(1), 'يناير');
      expect(ArabicDate.monthName(6), 'يونيو');
      expect(ArabicDate.monthName(12), 'ديسمبر');
    });

    test('returns the Levantine names when asked', () {
      expect(
        ArabicDate.monthName(1, style: ArabicMonthStyle.levantine),
        'كانون الثاني',
      );
      expect(
        ArabicDate.monthName(12, style: ArabicMonthStyle.levantine),
        'كانون الأول',
      );
    });

    test('throws for a month outside 1 to 12', () {
      expect(() => ArabicDate.monthName(0), throwsRangeError);
      expect(() => ArabicDate.monthName(13), throwsRangeError);
    });
  });

  group('ArabicDate.weekdayName', () {
    test('maps DateTime weekday numbers to Arabic names', () {
      expect(ArabicDate.weekdayName(DateTime.monday), 'الاثنين');
      expect(ArabicDate.weekdayName(DateTime.thursday), 'الخميس');
      expect(ArabicDate.weekdayName(DateTime.sunday), 'الأحد');
    });

    test('throws for a weekday outside 1 to 7', () {
      expect(() => ArabicDate.weekdayName(0), throwsRangeError);
      expect(() => ArabicDate.weekdayName(8), throwsRangeError);
    });
  });

  group('ArabicDate.format', () {
    final DateTime date = DateTime(2026, 12, 10);

    test('uses the default day month year pattern', () {
      expect(ArabicDate.format(date), '10 ديسمبر 2026');
    });

    test('prints Arabic-Indic digits when asked', () {
      expect(ArabicDate.format(date, arabicDigits: true), '١٠ ديسمبر ٢٠٢٦');
    });

    test('renders the weekday name', () {
      expect(
        ArabicDate.format(date, pattern: 'EEEE، d MMMM yyyy'),
        'الخميس، 10 ديسمبر 2026',
      );
    });

    test('renders numeric patterns', () {
      expect(ArabicDate.format(date, pattern: 'dd/MM/yyyy'), '10/12/2026');
      expect(ArabicDate.format(date, pattern: 'd/M/yy'), '10/12/26');
    });

    test('renders the Levantine month names', () {
      expect(
        ArabicDate.format(
          DateTime(2026, 1, 5),
          pattern: 'd MMMM yyyy',
          monthStyle: ArabicMonthStyle.levantine,
        ),
        '5 كانون الثاني 2026',
      );
    });

    test('pads the year to four digits', () {
      expect(ArabicDate.format(DateTime(5, 3, 2), pattern: 'yyyy'), '0005');
    });

    test('handles a leap day', () {
      expect(
        ArabicDate.format(DateTime(2024, 2, 29), pattern: 'yyyy-MM-dd'),
        '2024-02-29',
      );
    });

    test('copies characters that are not tokens', () {
      expect(ArabicDate.format(date, pattern: 'اليوم: d'), 'اليوم: 10');
    });
  });

  group('ArabicDate.relative', () {
    final DateTime from = DateTime(2026, 12, 10, 15);

    test('says اليوم for the same calendar day', () {
      expect(
        ArabicDate.relative(DateTime(2026, 12, 10, 2), from: from),
        'اليوم',
      );
    });

    test('says أمس for yesterday', () {
      expect(ArabicDate.relative(DateTime(2026, 12, 9), from: from), 'أمس');
    });

    test('says غدًا for tomorrow', () {
      expect(ArabicDate.relative(DateTime(2026, 12, 11), from: from), 'غدًا');
    });

    test('uses the dual form for two days', () {
      expect(
        ArabicDate.relative(DateTime(2026, 12, 12), from: from),
        'بعد يومين',
      );
      expect(
        ArabicDate.relative(DateTime(2026, 12, 8), from: from),
        'قبل يومين',
      );
    });

    test('uses the plural for three to ten days', () {
      expect(
        ArabicDate.relative(DateTime(2026, 12, 13), from: from),
        'بعد 3 أيام',
      );
      expect(
        ArabicDate.relative(DateTime(2026, 12, 7), from: from),
        'قبل 3 أيام',
      );
      expect(
        ArabicDate.relative(DateTime(2026, 12, 20), from: from),
        'بعد 10 أيام',
      );
    });

    test('uses the singular accusative from eleven days', () {
      expect(
        ArabicDate.relative(DateTime(2026, 12, 21), from: from),
        'بعد 11 يومًا',
      );
      expect(
        ArabicDate.relative(DateTime(2026, 11, 10), from: from),
        'قبل 30 يومًا',
      );
    });

    test('prints Arabic-Indic digits when asked', () {
      expect(
        ArabicDate.relative(
          DateTime(2026, 12, 13),
          from: from,
          arabicDigits: true,
        ),
        'بعد ٣ أيام',
      );
    });

    test('counts calendar days across a month boundary', () {
      expect(
        ArabicDate.relative(DateTime(2027, 1, 1), from: DateTime(2026, 12, 31)),
        'غدًا',
      );
    });

    test('defaults to now as the reference', () {
      expect(ArabicDate.relative(DateTime.now()), 'اليوم');
    });
  });
}
