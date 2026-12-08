import '../../profile/domain/profile.dart';
import '../../../core/utils/formatters.dart';
import 'craving_entry.dart';

/// Части суток для карты тяги. Час 0..23 → часть.
enum DayPart {
  night, // 0–6
  morning, // 6–12
  day, // 12–18
  evening; // 18–24

  static DayPart of(int hour) => DayPart.values[hour ~/ 6];
}

/// Статистика по одному триггеру.
class TriggerStat {
  const TriggerStat({
    required this.trigger,
    required this.count,
    required this.overcame,
    required this.avgIntensity,
  });

  final Trigger trigger;
  final int count;
  final int overcame;
  final double avgIntensity;

  double get winRate => overcame / count;
}

/// Что помогало и сколько раз.
class HelperStat {
  const HelperStat(this.helper, this.count);

  final String helper;
  final int count;
}

/// Сводка за неделю для сравнения «эта / прошлая».
class WeekStat {
  const WeekStat({required this.count, required this.avgIntensity});

  final int count;

  /// Средняя сила тяги 1..5, null — если записей не было.
  final double? avgIntensity;
}

/// Подробная аналитика тяги (функция NoSmoke+). Считается на телефоне.
class CravingAnalytics {
  const CravingAnalytics({
    required this.total,
    required this.overcame,
    required this.grid,
    required this.byHour,
    required this.triggers,
    required this.helpers,
    required this.thisWeek,
    required this.lastWeek,
    required this.riskiestWeekday,
    required this.riskiestPart,
  });

  final int total;
  final int overcame;

  /// Карта тяги: [день недели 0 = пн][часть суток].
  final List<List<int>> grid;

  /// Тяга по часам 0..23.
  final List<int> byHour;

  /// Триггеры по убыванию частоты.
  final List<TriggerStat> triggers;

  /// Что помогало (только победы), по убыванию.
  final List<HelperStat> helpers;
  final WeekStat thisWeek;
  final WeekStat lastWeek;

  /// Самая опасная клетка карты (явный лидер), иначе null.
  final int? riskiestWeekday; // 1 = понедельник
  final DayPart? riskiestPart;

  double? get winRate => total == 0 ? null : overcame / total;

  int get gridMax => grid.expand((r) => r).fold(0, (a, b) => a > b ? a : b);

  /// Триггер, с которым справляешься хуже всего (минимум 2 записи).
  TriggerStat? get hardestTrigger {
    TriggerStat? worst;
    for (final t in triggers) {
      if (t.count < 2) continue;
      if (worst == null || t.winRate < worst.winRate) worst = t;
    }
    return worst != null && worst.winRate < 1 ? worst : null;
  }
}

/// Минимум записей, чтобы подробная аналитика имела смысл.
const minEntriesForAnalytics = 5;

CravingAnalytics computeAnalytics(List<CravingEntry> entries, DateTime now) {
  final grid = List.generate(7, (_) => List.filled(DayPart.values.length, 0));
  final byHour = List.filled(24, 0);
  final trig = <Trigger, List<CravingEntry>>{};
  final helped = <String, int>{};
  for (final e in entries) {
    grid[e.at.weekday - 1][DayPart.of(e.at.hour).index]++;
    byHour[e.at.hour]++;
    if (e.trigger != null) (trig[e.trigger!] ??= []).add(e);
    if (e.overcame && e.helped.isNotEmpty) {
      helped[e.helped] = (helped[e.helped] ?? 0) + 1;
    }
  }

  final triggers = [
    for (final MapEntry(key: t, value: es) in trig.entries)
      TriggerStat(
        trigger: t,
        count: es.length,
        overcame: es.where((e) => e.overcame).length,
        avgIntensity: es.fold<int>(0, (a, e) => a + e.intensity) / es.length,
      ),
  ]..sort((a, b) => b.count.compareTo(a.count));

  final helpers = [
    for (final MapEntry(key: h, value: n) in helped.entries) HelperStat(h, n),
  ]..sort((a, b) => b.count.compareTo(a.count));

  final today = dateOnly(now);
  WeekStat week(int startDaysAgo) {
    final from = DateTime(today.year, today.month, today.day - startDaysAgo);
    final to = DateTime(from.year, from.month, from.day + 7);
    final es = entries
        .where((e) => !e.at.isBefore(from) && e.at.isBefore(to))
        .toList();
    return WeekStat(
      count: es.length,
      avgIntensity: es.isEmpty
          ? null
          : es.fold<int>(0, (a, e) => a + e.intensity) / es.length,
    );
  }

  // Самая опасная клетка: встречается хотя бы дважды и без ничьей.
  var max = 0;
  var tie = false;
  int? wd;
  DayPart? part;
  for (var d = 0; d < 7; d++) {
    for (final p in DayPart.values) {
      final v = grid[d][p.index];
      if (v > max) {
        max = v;
        wd = d + 1;
        part = p;
        tie = false;
      } else if (v == max && v > 0) {
        tie = true;
      }
    }
  }
  final clear = max >= 2 && !tie;

  return CravingAnalytics(
    total: entries.length,
    overcame: entries.where((e) => e.overcame).length,
    grid: grid,
    byHour: byHour,
    triggers: triggers,
    helpers: helpers,
    thisWeek: week(6),
    lastWeek: week(13),
    riskiestWeekday: clear ? wd : null,
    riskiestPart: clear ? part : null,
  );
}
