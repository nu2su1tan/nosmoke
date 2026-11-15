import 'package:flutter_test/flutter_test.dart';
import 'package:nosmoke/features/achievements/domain/achievements.dart';
import 'package:nosmoke/features/progress/domain/progress.dart';

ProgressSnapshot _snap({Duration best = Duration.zero, int cigs = 0}) =>
    ProgressSnapshot(
      started: true,
      daysInProgram: 0,
      cigsAvoided: cigs,
      moneySaved: 0,
      lifeRegained: Duration.zero,
      smokeFree: Duration.zero,
      bestStreak: best,
      streakActive: true,
      relapseCount: 0,
    );

Set<String> _unlocked(ProgressSnapshot s) => {
  for (final a in computeAchievements(s))
    if (a.unlocked) a.id,
};

void main() {
  newlyUnlockedTests();
  test('nothing unlocked at the start', () {
    expect(_unlocked(_snap()), isEmpty);
  });

  test('streak achievements follow the best streak', () {
    expect(_unlocked(_snap(best: const Duration(days: 8))), {
      'streak_1',
      'streak_3',
      'streak_7',
    });
  });

  test('cigarette achievements', () {
    expect(_unlocked(_snap(cigs: 500)), {'cigs_100', 'cigs_500'});
  });

  test('cards carry names and progress', () {
    final l = computeAchievements(_snap(best: const Duration(days: 62)));
    expect(l.first.title, 'Семя');
    expect(l.firstWhere((a) => a.id == 'streak_100').current, 62);
  });

  test('russian plural forms', () {
    final titles = computeAchievements(
      _snap(),
    ).map((a) => a.description).toList();
    expect(titles, contains('1 день без сигарет'));
    expect(titles, contains('3 дня без сигарет'));
    expect(titles, contains('7 дней без сигарет'));
  });
}

void newlyUnlockedTests() {
  test('newlyUnlocked returns only unseen unlocked achievements', () {
    final all = computeAchievements(_snap(best: const Duration(days: 3)));
    expect(newlyUnlocked(all, {}).map((a) => a.id), ['streak_1', 'streak_3']);
    expect(newlyUnlocked(all, {'streak_1'}).map((a) => a.id), ['streak_3']);
    expect(newlyUnlocked(all, {'streak_1', 'streak_3'}), isEmpty);
  });
}
