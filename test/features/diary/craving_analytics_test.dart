import 'package:flutter_test/flutter_test.dart';
import 'package:nosmoke/l10n/app_localizations_ru.dart';
import 'package:nosmoke/features/diary/domain/craving_analytics.dart';
import 'package:nosmoke/features/diary/domain/craving_entry.dart';
import 'package:nosmoke/features/profile/domain/profile.dart';

// Понедельник, 7 декабря 2026, полдень.
final _now = DateTime(2026, 12, 7, 12);

CravingEntry _e(
  DateTime at, {
  Trigger? trigger,
  int intensity = 3,
  bool overcame = true,
  String helped = '',
}) => CravingEntry(
  id: at.toIso8601String(),
  at: at,
  trigger: trigger,
  intensity: intensity,
  overcame: overcame,
  helped: helped,
);

void main() {
  test('day parts split the day into four blocks of six hours', () {
    expect(DayPart.of(0), DayPart.night);
    expect(DayPart.of(5), DayPart.night);
    expect(DayPart.of(6), DayPart.morning);
    expect(DayPart.of(13), DayPart.day);
    expect(DayPart.of(23), DayPart.evening);
  });

  test('the map counts cravings by weekday and part of the day', () {
    final a = computeAnalytics([
      _e(DateTime(2026, 12, 1, 20)), // вторник, вечер
      _e(DateTime(2026, 12, 1, 21)),
      _e(DateTime(2026, 11, 24, 19)), // тоже вторник, вечер
      _e(DateTime(2026, 12, 3, 8)), // четверг, утро
    ], _now);
    expect(a.grid[1][DayPart.evening.index], 3);
    expect(a.grid[3][DayPart.morning.index], 1);
    expect(a.gridMax, 3);
    expect(a.riskiestWeekday, 2);
    expect(a.riskiestPart, DayPart.evening);
    expect(a.byHour[20], 1);
  });

  test('no riskiest time on a tie or with single entries', () {
    final tie = computeAnalytics([
      _e(DateTime(2026, 12, 1, 20)),
      _e(DateTime(2026, 12, 1, 21)),
      _e(DateTime(2026, 12, 3, 8)),
      _e(DateTime(2026, 12, 3, 9)),
    ], _now);
    expect(tie.riskiestWeekday, isNull);
    final single = computeAnalytics([_e(DateTime(2026, 12, 1, 20))], _now);
    expect(single.riskiestPart, isNull);
  });

  test('triggers are sorted by count with their own win rate', () {
    final a = computeAnalytics([
      _e(DateTime(2026, 12, 1, 9), trigger: Trigger.coffee, intensity: 2),
      _e(DateTime(2026, 12, 2, 9), trigger: Trigger.coffee, intensity: 4),
      _e(DateTime(2026, 12, 3, 9), trigger: Trigger.coffee, overcame: false),
      _e(DateTime(2026, 12, 4, 22), trigger: Trigger.alcohol, overcame: false),
      _e(DateTime(2026, 12, 5, 22), trigger: Trigger.alcohol, overcame: false),
      _e(DateTime(2026, 12, 5, 12), trigger: Trigger.stress),
      _e(DateTime(2026, 12, 5, 13)),
    ], _now);
    expect(a.triggers.map((t) => t.trigger), [
      Trigger.coffee,
      Trigger.alcohol,
      Trigger.stress,
    ]);
    expect(a.triggers.first.count, 3);
    expect(a.triggers.first.winRate, closeTo(2 / 3, 1e-9));
    expect(a.triggers.first.avgIntensity, 3);
    // Стресс пережит в 100%, но это одна запись: в «самый трудный» идут
    // только триггеры минимум с двумя записями.
    expect(a.hardestTrigger!.trigger, Trigger.alcohol);
    expect(a.winRate, closeTo(4 / 7, 1e-9));
  });

  test('no hardest trigger when every one was overcome', () {
    final a = computeAnalytics([
      _e(DateTime(2026, 12, 1, 9), trigger: Trigger.coffee),
      _e(DateTime(2026, 12, 2, 9), trigger: Trigger.coffee),
    ], _now);
    expect(a.hardestTrigger, isNull);
  });

  test('helpers count only cravings that were overcome', () {
    final a = computeAnalytics([
      _e(DateTime(2026, 12, 1, 9), helped: 'Вода'),
      _e(DateTime(2026, 12, 2, 9), helped: 'Вода'),
      _e(DateTime(2026, 12, 3, 9), helped: 'Прогулка'),
      _e(DateTime(2026, 12, 4, 9), helped: 'Прогулка', overcame: false),
      _e(DateTime(2026, 12, 4, 10), helped: 'Прогулка', overcame: false),
    ], _now);
    expect(a.helpers.map((h) => '${h.helper}:${h.count}'), [
      'Вода:2',
      'Прогулка:1',
    ]);
  });

  test('weeks are the last 7 days and the 7 days before them', () {
    final a = computeAnalytics([
      _e(DateTime(2026, 12, 7, 8), intensity: 2), // сегодня
      _e(DateTime(2026, 12, 1, 8), intensity: 4), // 6 дней назад — эта неделя
      _e(DateTime(2026, 11, 30, 23), intensity: 5), // 7 дней назад — прошлая
      _e(DateTime(2026, 11, 24, 0), intensity: 3), // 13 дней назад — прошлая
      _e(DateTime(2026, 11, 23, 23)), // 14 дней назад — не считается
    ], _now);
    expect(a.thisWeek.count, 2);
    expect(a.thisWeek.avgIntensity, 3);
    expect(a.lastWeek.count, 2);
    expect(a.lastWeek.avgIntensity, 4);
  });

  test('empty diary gives empty analytics', () {
    final a = computeAnalytics(const [], _now);
    expect(a.total, 0);
    expect(a.winRate, isNull);
    expect(a.gridMax, 0);
    expect(a.thisWeek.avgIntensity, isNull);
  });

  test('counts are declined in Russian', () {
    final ru = AppL10nRu();
    expect(ru.caHelperTimes(1), '1 раз');
    expect(ru.caHelperTimes(2), '2 раза');
    expect(ru.caHelperTimes(5), '5 раз');
    expect(ru.caTriggerSub(3, 67, '3,0'), '3 раза · пережито 67% · сила 3,0');
  });
}
