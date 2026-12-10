import 'package:arabic_kit/arabic_kit.dart';

/// Walks through every feature of the package.
///
/// Run it with `dart run example/example.dart`.
void main() {
  print('--- Digits ---');
  print(ArabicDigits.toWestern('١٢٣٤٥')); // 12345
  print(ArabicDigits.toArabic('2026')); // ٢٠٢٦
  print(ArabicDigits.parse('١٬٢٣٤٬٥٦٧')); // 1234567
  print(ArabicDigits.tryParse('ليس رقما')); // null
  print(ArabicDigits.format(1234567)); // ١٬٢٣٤٬٥٦٧
  print(ArabicDigits.format(3.14159, fractionDigits: 2)); // ٣٫١٤

  print('--- Text ---');
  print(ArabicText.stripDiacritics('مُحَمَّد')); // محمد
  print(ArabicText.normalize('مَدْرَسَةٌ')); // مدرسه
  print(ArabicText.normalizeYa('على')); // علي
  print(ArabicText.isMostlyArabic('مرحبا بالعالم')); // true
  print(ArabicText.arabicRatio('مرحبا Hello')); // 0.5

  print('--- Dates ---');
  final DateTime now = DateTime(2026, 12, 10);
  print(ArabicDate.monthName(12)); // ديسمبر
  print(
    ArabicDate.monthName(12, style: ArabicMonthStyle.levantine),
  ); // كانون الأول
  print(ArabicDate.weekdayName(now.weekday)); // الخميس
  print(ArabicDate.format(now)); // 10 ديسمبر 2026
  print(
    ArabicDate.format(now, pattern: 'EEEE، d MMMM yyyy', arabicDigits: true),
  );
  print(
    ArabicDate.relative(now.subtract(const Duration(days: 1)), from: now),
  ); // أمس
  print(
    ArabicDate.relative(now.add(const Duration(days: 3)), from: now),
  ); // بعد 3 أيام
}
