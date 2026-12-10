# arabic_kit

[![CI](https://github.com/YaraMohamedd/arabic_kit/actions/workflows/ci.yml/badge.svg)](https://github.com/YaraMohamedd/arabic_kit/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

Pure Dart utilities for Arabic apps: Arabic-Indic digits, Arabic text
normalisation, and Arabic date and relative-time formatting.

No dependencies outside the Dart SDK. No Flutter dependency, so it runs under
plain `dart test`, in Flutter apps, on the server and in command line tools.

## Why

Every Arabic app rewrites the same handful of helpers: turning `١٢٣` into
`123` so an API accepts it, stripping tashkeel so search matches what the user
typed, printing `10 ديسمبر 2026` without pulling in a full internationalisation
stack. `arabic_kit` collects those helpers in one small, tested package.

## Install

```yaml
dependencies:
  arabic_kit: ^0.1.0
```

```dart
import 'package:arabic_kit/arabic_kit.dart';
```

## Digits

Arabic-Indic digits (`٠١٢٣٤٥٦٧٨٩`) are what users type and read; Western digits
are what APIs, databases and URLs expect.

```dart
ArabicDigits.toWestern('١٢٣');        // '123'
ArabicDigits.toArabic('2026');        // '٢٠٢٦'
ArabicDigits.toWestern('السعر ١٢٣');  // 'السعر 123'

// Mixed digit sets and Arabic separators are accepted.
ArabicDigits.parse('١٬٢٣٤٬٥٦٧');      // 1234567
ArabicDigits.parse('-١٢٣');           // -123
ArabicDigits.tryParse('ليس رقما');    // null
ArabicDigits.parseDouble('١٢٫٥');     // 12.5
ArabicDigits.parseDouble('12.5');     // 12.5

// Formatting with Arabic grouping and decimal separators.
ArabicDigits.format(1234567);                          // '١٬٢٣٤٬٥٦٧'
ArabicDigits.format(1234.5);                           // '١٬٢٣٤٫٥'
ArabicDigits.format(3.14159, fractionDigits: 2);       // '٣٫١٤'
ArabicDigits.format(1234, arabicDigits: false);        // '1٬234'
ArabicDigits.format(
  1234.5,
  arabicDigits: false,
  groupSeparator: ',',
  decimalSeparator: '.',
);                                                     // '1,234.5'
```

`parse` and `parseDouble` throw a `FormatException` on bad input; the `tryParse`
variants return `null` instead.

## Text

```dart
ArabicText.stripTashkeel('مُحَمَّد');   // 'محمد'
ArabicText.stripTatweel('مـــحمد');     // 'محمد'
ArabicText.stripDiacritics('مُحَـمَّد'); // 'محمد'

ArabicText.normalizeAlef('أحمد آمنة'); // 'احمد امنة'
ArabicText.normalizeYa('على');         // 'علي'
ArabicText.normalizeTaMarbuta('مدرسة');// 'مدرسه'

// Every rule at once, for search keys and comparisons.
ArabicText.normalize('مَدْرَسَةٌ');     // 'مدرسه'

ArabicText.containsArabic('Hello مرحبا');      // true
ArabicText.arabicRatio('مرحبا Hello');         // 0.5
ArabicText.isMostlyArabic('مرحبا بالعالم');    // true
ArabicText.isMostlyArabic('Hello world');      // false
```

`normalize` changes spelling (`على` becomes `علي`), so use it for keys and
comparisons, not for text you display.

`arabicRatio` counts Arabic and Latin letters only, ignoring digits,
punctuation and diacritics. `isMostlyArabic` is true when a string has at least
one Arabic letter and its ratio is at least `threshold` (default `0.5`).

## Dates

```dart
ArabicDate.monthName(12); // 'ديسمبر'
ArabicDate.monthName(1, style: ArabicMonthStyle.levantine); // 'كانون الثاني'
ArabicDate.weekdayName(DateTime.thursday); // 'الخميس'

ArabicDate.format(DateTime(2026, 12, 10));                  // '10 ديسمبر 2026'
ArabicDate.format(DateTime(2026, 12, 10), arabicDigits: true); // '١٠ ديسمبر ٢٠٢٦'
ArabicDate.format(
  DateTime(2026, 12, 10),
  pattern: 'EEEE، d MMMM yyyy',
);                                                          // 'الخميس، 10 ديسمبر 2026'

ArabicDate.relative(DateTime(2026, 12, 10)); // 'اليوم'
ArabicDate.relative(DateTime(2026, 12, 9));  // 'أمس'
ArabicDate.relative(DateTime(2026, 12, 13)); // 'بعد 3 أيام'
```

Pattern tokens: `yyyy`, `yy`, `MMMM`, `MMM`, `MM`, `M`, `dd`, `d`, `EEEE`, `EEE`.
Anything else in the pattern is copied as written. Arabic month names are not
abbreviated, so `MMM` and `EEE` render the full name.

`relative` counts calendar days and returns `اليوم`, `أمس`, `غدًا`, `بعد يومين`,
`قبل 3 أيام`, `بعد 11 يومًا` and so on. Pass `from:` to measure against a date
other than now, and `arabicDigits: true` for `بعد ٣ أيام`.

## Example

`example/example.dart` runs every feature:

```bash
dart run example/example.dart
```

## Testing

```bash
dart pub get
dart format --output=none --set-exit-if-changed .
dart analyze --fatal-infos
dart test
```

CI runs the same three checks on every push and pull request.

## License

MIT, see [LICENSE](LICENSE).
