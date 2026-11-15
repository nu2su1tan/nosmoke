import '../../progress/domain/progress.dart';
import '../../../l10n/tr.dart';

enum AchievementKind { streak, cigarettes }

class Achievement {
  const Achievement({
    required this.id,
    required this.kind,
    required this.value,
    this.current = 0,
    required this.title,
    required this.description,
    required this.unlocked,
  });

  final String id;
  final AchievementKind kind;

  /// Число дней серии или не выкуренных сигарет.
  final int value;

  /// Сколько уже набрано (дни лучшей серии или не выкуренные сигареты).
  final int current;
  final String title;
  final String description;
  final bool unlocked;
}

const _streakDays = [1, 3, 7, 14, 30, 100, 365];
const _cigsMilestones = [100, 500, 1000];

String? _streakName(int d) => switch (d) {
  1 => tr.achSeed,
  3 => tr.achSprout,
  7 => tr.achShoot,
  14 => tr.achBud,
  30 => tr.achBloom,
  100 => tr.achTree,
  365 => tr.achCrown,
  _ => null,
};

String? _cigsName(int c) => switch (c) {
  100 => tr.achBreath,
  500 => tr.achAir,
  1000 => tr.achLungs,
  _ => null,
};

/// Достижения считаются по лучшей серии, поэтому срыв их не отнимает.
List<Achievement> computeAchievements(ProgressSnapshot s) => [
  for (final d in _streakDays)
    Achievement(
      id: 'streak_$d',
      kind: AchievementKind.streak,
      value: d,
      current: s.bestStreak.inDays,
      title: _streakName(d) ?? tr.achDaysTitle(d),
      description: tr.achDaysDesc(d),
      unlocked: s.bestStreak >= Duration(days: d),
    ),
  for (final c in _cigsMilestones)
    Achievement(
      id: 'cigs_$c',
      kind: AchievementKind.cigarettes,
      value: c,
      current: s.cigsAvoided,
      title: _cigsName(c) ?? tr.achCigsTitle(c),
      description: tr.achCigsDesc(c),
      unlocked: s.cigsAvoided >= c,
    ),
];

/// Id достижений, которые получены, но ещё не показаны пользователю.
List<Achievement> newlyUnlocked(List<Achievement> all, Set<String> seen) => [
  for (final a in all)
    if (a.unlocked && !seen.contains(a.id)) a,
];
