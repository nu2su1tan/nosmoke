import 'package:flutter_test/flutter_test.dart';
import 'package:nosmoke/core/utils/formatters.dart';
import 'package:nosmoke/features/profile/domain/profile.dart';
import 'package:nosmoke/features/progress/domain/progress.dart';
import 'package:nosmoke/features/relapse/domain/relapse.dart';

import '../../helpers/fakes.dart';

void main() {
  useRussianLocale();
  final p = makeProfile(); // старт 2026-01-01, «сразу»

  test('without relapses clean days equal the streak in full days', () {
    final s = computeProgress(p, [], DateTime(2026, 1, 13, 10));
    expect(s.cleanDays, 12);
    expect(s.smokeFree.inDays, 12);
  });

  test('a relapse removes only its own day, not the whole count', () {
    final s = computeProgress(p, [
      Relapse(at: DateTime(2026, 1, 8, 22)),
    ], DateTime(2026, 1, 13, 10));
    expect(s.cleanDays, 11);
    expect(s.smokeFree.inDays, 4); // серия — с момента срыва
    expect(s.bestStreak.inDays, 7);
  });

  test('a relapse today does not take away past days', () {
    final s = computeProgress(p, [
      Relapse(at: DateTime(2026, 1, 13, 9)),
    ], DateTime(2026, 1, 13, 10));
    expect(s.cleanDays, 12);
    expect(s.smokeFree.inHours, 1);
  });

  test('two relapses on one day count as one lost day', () {
    final s = computeProgress(p, [
      Relapse(at: DateTime(2026, 1, 5, 9)),
      Relapse(at: DateTime(2026, 1, 5, 20)),
    ], DateTime(2026, 1, 13, 10));
    expect(s.cleanDays, 11);
  });

  test('span has units and no seconds, so it is not read as a clock', () {
    expect(
      formatSpan(const Duration(hours: 10, minutes: 5, seconds: 36)),
      '10 ч 05 мин',
    );
    expect(
      formatSpan(const Duration(days: 4, hours: 3, minutes: 9)),
      '4 дн 3 ч 09 мин',
    );
  });

  test('money groups thousands with a non-breaking space', () {
    expect(groupThousands(24400), '24 400');
    expect(groupThousands(1234567), '1 234 567');
    expect(groupThousands(999), '999');
    expect(groupThousands(-1500), '-1 500');
  });

  test('relapse keeps its trigger through json', () {
    final r = Relapse.fromJson(
      Relapse(at: DateTime(2026, 1, 2), trigger: Trigger.stress).toJson(),
    );
    expect(r.trigger, Trigger.stress);
    // Старые записи без триггера читаются как раньше.
    final old = Relapse.fromJson({'at': '2026-01-02T00:00:00.000', 'count': 1});
    expect(old.trigger, isNull);
  });
}
