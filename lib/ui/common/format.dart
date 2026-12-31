import 'package:intl/intl.dart';

import '../../domain/day.dart';

String _locale(String lang) => lang == 'pt' ? 'pt_PT' : 'en';

/// Up to [digits] decimals, with the language's decimal mark.
String fmtNumber(double v, String lang, {int digits = 1}) {
  final f = NumberFormat.decimalPattern(_locale(lang))
    ..maximumFractionDigits = digits
    ..minimumFractionDigits = 0;
  // Avoids showing "-0".
  return f.format(v.abs() < 0.5 / _pow10(digits) ? 0 : v);
}

double _pow10(int n) => n == 0 ? 1 : 10 * _pow10(n - 1);

String fmtPercent(double v, String lang, {int digits = 1}) =>
    '${fmtNumber(v, lang, digits: digits)}%';

String fmtDay(Day d, String lang) => _date(d, 'd MMM', lang);
String fmtDayLong(Day d, String lang) => _date(d, lang == 'pt' ? "EEEE, d 'de' MMMM" : 'EEEE, d MMMM', lang);
String fmtWeekday(Day d, String lang) => _date(d, 'EEE', lang);

String fmtMonth(int month, String lang) => _date(Day(2027, month, 1), 'MMMM', lang);

String fmtMonthShort(int month, String lang) => _date(Day(2027, month, 1), 'MMM', lang);

String _date(Day d, String pattern, String lang) =>
    DateFormat(pattern, _locale(lang)).format(DateTime(d.year, d.month, d.day)).replaceAll('.', '');

/// Starts a sentence or a heading.
String capital(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

/// Completes a typed web address. Empty stays empty; null means unusable.
String? cleanLink(String input) {
  final s = input.trim();
  if (s.isEmpty) return '';
  final uri = Uri.tryParse(s.contains('://') ? s : 'https://$s');
  final web = uri != null && (uri.scheme == 'https' || uri.scheme == 'http');
  return web && uri.host.contains('.') && !s.contains(' ') ? uri.toString() : null;
}

/// Accepts a decimal comma or point.
double? parseDecimal(String input) {
  final s = input.trim().replaceAll(',', '.');
  return RegExp(r'^\d+(\.\d*)?$').hasMatch(s) ? double.tryParse(s) : null;
}
