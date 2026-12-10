/// Pure Dart utilities for Arabic text, digits and dates.
///
/// The library has no dependencies outside the Dart SDK, so it runs under
/// `dart test`, in Flutter apps, on the server and in command line tools.
///
/// ```dart
/// import 'package:arabic_kit/arabic_kit.dart';
///
/// void main() {
///   print(ArabicDigits.toWestern('١٢٣')); // 123
///   print(ArabicText.normalize('مَدْرَسَةٌ')); // مدرسه
///   print(ArabicDate.format(DateTime(2026, 12, 10))); // 10 ديسمبر 2026
/// }
/// ```
library;

export 'src/dates.dart';
export 'src/digits.dart';
export 'src/text.dart';
