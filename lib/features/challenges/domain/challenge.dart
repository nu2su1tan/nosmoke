// ignore_for_file: prefer_initializing_formals
import '../../diary/domain/craving_entry.dart';
import '../../relapse/domain/relapse.dart';
import '../../../l10n/tr.dart';

enum ChallengeKind {
  /// Дней подряд без срывов (серия сбрасывается срывом).
  noRelapseDays,

  /// Сколько раз удалось пережить тягу (записи дневника «справился»).
  cravingsOvercome,
}

class ChallengeDef {
  const ChallengeDef({
    required this.id,
    required String Function() title,
    required String Function() description,
    required this.kind,
    required this.goal,
  }) : _title = title,
       _description = description;

  String get title => _title();
  String get description => _description();

  final String id;
  final String Function() _title;
  final String Function() _description;
  final ChallengeKind kind;
  final int goal;

  String get unit => switch (kind) {
    ChallengeKind.noRelapseDays => tr.chUnitDays,
    ChallengeKind.cravingsOvercome => tr.chUnitTimes,
  };
}

final challengeDefs = <ChallengeDef>[
  ChallengeDef(
    id: 'week',
    title: () => tr.ch1t,
    description: () => tr.ch1d,
    kind: ChallengeKind.noRelapseDays,
    goal: 7,
  ),
  ChallengeDef(
    id: 'two_weeks',
    title: () => tr.ch2t,
    description: () => tr.ch2d,
    kind: ChallengeKind.noRelapseDays,
    goal: 14,
  ),
  ChallengeDef(
    id: 'month',
    title: () => tr.ch3t,
    description: () => tr.ch3d,
    kind: ChallengeKind.noRelapseDays,
    goal: 30,
  ),
  ChallengeDef(
    id: 'cravings_10',
    title: () => tr.ch4t,
    description: () => tr.ch4d,
    kind: ChallengeKind.cravingsOvercome,
    goal: 10,
  ),
  ChallengeDef(
    id: 'cravings_30',
    title: () => tr.ch5t,
    description: () => tr.ch5d,
    kind: ChallengeKind.cravingsOvercome,
    goal: 30,
  ),
];

ChallengeDef? challengeById(String id) {
  for (final d in challengeDefs) {
    if (d.id == id) return d;
  }
  return null;
}

/// Челлендж, в который вступил пользователь.
class JoinedChallenge {
  const JoinedChallenge({
    required this.id,
    required this.joinedAt,
    this.completedAt,
  });

  final String id;
  final DateTime joinedAt;
  final DateTime? completedAt;

  JoinedChallenge copyWith({DateTime? completedAt}) => JoinedChallenge(
    id: id,
    joinedAt: joinedAt,
    completedAt: completedAt ?? this.completedAt,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'joinedAt': joinedAt.toIso8601String(),
    'completedAt': completedAt?.toIso8601String(),
  };

  factory JoinedChallenge.fromJson(Map<String, dynamic> j) => JoinedChallenge(
    id: j['id'] as String,
    joinedAt: DateTime.parse(j['joinedAt'] as String),
    completedAt: j['completedAt'] == null
        ? null
        : DateTime.parse(j['completedAt'] as String),
  );
}

/// Текущий прогресс по челленджу (в единицах цели), не больше цели.
int challengeProgress(
  ChallengeDef def,
  DateTime joinedAt,
  List<Relapse> relapses,
  List<CravingEntry> diary,
  DateTime now,
) {
  final value = switch (def.kind) {
    ChallengeKind.noRelapseDays => () {
      var start = joinedAt;
      for (final r in _sortedRelapses(relapses)) {
        if (r.at.isAfter(start) && !r.at.isAfter(now)) start = r.at;
      }
      return now.isBefore(start) ? 0 : now.difference(start).inDays;
    }(),
    ChallengeKind.cravingsOvercome =>
      diary
          .where(
            (e) => e.overcame && !e.at.isBefore(joinedAt) && !e.at.isAfter(now),
          )
          .length,
  };
  return value > def.goal ? def.goal : value;
}

List<Relapse> _sortedRelapses(List<Relapse> relapses) =>
    [...relapses]..sort((a, b) => a.at.compareTo(b.at));

/// Выполнен ли челлендж к моменту [now]. Для серии без срывов засчитывается
/// любая серия не короче цели с момента вступления, даже если потом был
/// срыв: иначе срыв, записанный раньше проверки, «отменял» бы победу.
bool challengeDone(
  ChallengeDef def,
  DateTime joinedAt,
  List<Relapse> relapses,
  List<CravingEntry> diary,
  DateTime now,
) {
  if (def.kind != ChallengeKind.noRelapseDays) {
    return challengeProgress(def, joinedAt, relapses, diary, now) >= def.goal;
  }
  var start = joinedAt;
  var best = Duration.zero;
  for (final r in _sortedRelapses(relapses)) {
    if (!r.at.isAfter(start) || r.at.isAfter(now)) continue;
    final gap = r.at.difference(start);
    if (gap > best) best = gap;
    start = r.at;
  }
  if (!now.isBefore(start)) {
    final current = now.difference(start);
    if (current > best) best = current;
  }
  return best.inDays >= def.goal;
}
