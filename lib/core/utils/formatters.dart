import 'package:intl/intl.dart';

import '../../l10n/tr.dart';

/// «1500 ₸». Если валюта не задана, возвращает просто число.
String formatMoney(double v, [String currency = '']) {
  final n = v.round().toString();
  return currency.trim().isEmpty ? n : '$n ${currency.trim()}';
}

String formatDate(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}.${d.year}';

String two(int n) => n.toString().padLeft(2, '0');

/// «3 д 04:15:09» / «04:15:09»
String formatDuration(Duration d, {bool withDays = true}) {
  final days = d.inDays;
  final h = d.inHours % 24;
  final m = d.inMinutes % 60;
  final s = d.inSeconds % 60;
  final hms = '${two(h)}:${two(m)}:${two(s)}';
  return withDays && days > 0 ? tr.durDays(days, hms) : hms;
}

DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

/// Число календарных дней от [a] до [b] (по датам, без учёта времени суток).
/// В отличие от `Duration.inDays` не ломается при переводе часов (DST).
int daysBetween(DateTime a, DateTime b) => DateTime.utc(
  b.year,
  b.month,
  b.day,
).difference(DateTime.utc(a.year, a.month, a.day)).inDays;

/// «понедельник, 9 ноября» / «Monday, November 9»
String formatLongDate(DateTime d) {
  try {
    return DateFormat.MMMMEEEEd(tr.localeName).format(d);
  } catch (_) {
    // Данные локали не загружены (например, в юнит-тестах).
    return DateFormat.MMMMEEEEd('ru').format(d);
  }
}

/// «только что», «5 мин назад», «3 ч назад», «вчера», иначе дата.
String formatAgo(DateTime t, DateTime now) {
  final d = now.difference(t);
  if (d.isNegative || d.inMinutes < 1) return tr.agoJustNow;
  if (d.inMinutes < 60) return tr.agoMinutes(d.inMinutes);
  if (d.inHours < 24) return tr.agoHours(d.inHours);
  if (daysBetween(t, now) == 1) return tr.agoYesterday;
  return formatDate(t);
}
