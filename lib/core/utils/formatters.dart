import 'package:intl/intl.dart';

import '../../l10n/tr.dart';

/// «24 400 ₸». Если валюта не задана, возвращает просто число.
String formatMoney(double v, [String currency = '']) {
  final n = groupThousands(v.round());
  return currency.trim().isEmpty ? n : '$n\u00A0${currency.trim()}';
}

/// «24 400»: тысячи через неразрывный пробел, чтобы число не переносилось.
String groupThousands(int n) {
  final digits = n.abs().toString();
  final buf = StringBuffer(n < 0 ? '-' : '');
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buf.write('\u00A0');
    buf.write(digits[i]);
  }
  return buf.toString();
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

/// «4 дн 10 ч 05 мин» / «10 ч 05 мин»: длительность с единицами, без секунд,
/// чтобы её нельзя было принять за время суток.
String formatSpan(Duration d) {
  final days = d.inDays;
  final h = d.inHours % 24;
  final m = two(d.inMinutes % 60);
  return days > 0 ? tr.spanDHM(days, h, m) : tr.spanHM(d.inHours, m);
}

/// «Сегодня», «Вчера» или «Воскресенье, 6 декабря»: заголовок дня.
String formatDayHeader(DateTime d, DateTime now) {
  final diff = daysBetween(d, now);
  if (diff == 0) return tr.today;
  if (diff == 1) return tr.yesterday;
  final s = formatLongDate(d);
  return s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
}

/// «Сегодня, 8 декабря», «Завтра, 9 декабря» или «Понедельник, 14 декабря»:
/// дата, которую не нужно расшифровывать.
String formatHumanDate(DateTime d, DateTime now) {
  final diff = daysBetween(now, d);
  final dm = formatDayMonth(d);
  if (diff == 0) return '${tr.today}, $dm';
  if (diff == 1) return '${tr.tomorrow}, $dm';
  if (diff == -1) return '${tr.yesterday}, $dm';
  return formatDayHeader(d, now);
}

/// «3 декабря» / «December 3»
String formatDayMonth(DateTime d) {
  try {
    return DateFormat.MMMMd(tr.localeName).format(d);
  } catch (_) {
    return DateFormat.MMMMd('ru').format(d);
  }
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

/// Одна цифра после запятой с разделителем языка: «2,8» / «2.8».
String formatDecimal1(double v) {
  final s = v.toStringAsFixed(1);
  return tr.localeName.startsWith('en') ? s : s.replaceAll('.', ',');
}

/// «8 декабря 2026 г.» / «December 8, 2026»: дата с годом для документов.
String formatFullDate(DateTime d) {
  try {
    return DateFormat.yMMMMd(tr.localeName).format(d);
  } catch (_) {
    return DateFormat.yMMMMd('ru').format(d);
  }
}
