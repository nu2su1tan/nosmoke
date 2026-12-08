import 'package:flutter/material.dart';

import '../../../app/session.dart';
import '../../../core/ui/app_type.dart';
import '../../../core/widgets/tick_builder.dart';
import '../../../l10n/tr.dart';
import '../../challenges/presentation/challenges_screen.dart';
import '../../progress/domain/progress.dart';
import '../domain/achievements.dart';
import 'achievement_card.dart';

/// Вкладка «Награды»: достижения за серию и не выкуренные сигареты, ниже —
/// челленджи, которые человек принимает сам.
class RewardsView extends StatelessWidget {
  const RewardsView({super.key, required this.session});

  final Session session;

  @override
  Widget build(BuildContext context) {
    final s = session;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ListenableBuilder(
          listenable: Listenable.merge([s.relapses, s.smoked]),
          builder: (context, _) => TickBuilder(
            interval: const Duration(seconds: 30),
            builder: (context, now) => AchievementsGrid(s: s.progressNow(now)),
          ),
        ),
        ChallengesList(controller: s.challenges),
      ],
    );
  }
}

class AchievementsGrid extends StatelessWidget {
  const AchievementsGrid({super.key, required this.s});

  final ProgressSnapshot s;

  /// Полоска прогресса только у ближайшего не полученного в своей группе.
  Widget _tile(BuildContext context, List<Achievement> list, int i) {
    final a = list[i];
    final firstLocked =
        !a.unlocked &&
        !list.take(i).any((o) => o.kind == a.kind && !o.unlocked);
    return KeyedSubtree(
      key: Key('achievement-${a.id}-${a.unlocked ? 'unlocked' : 'locked'}'),
      child: GestureDetector(
        onTap: a.unlocked ? () => showAchievementPopup(context, a) : null,
        child: AchievementCard(a: a, showProgress: firstLocked),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final list = computeAchievements(s);
    final unlocked = list.where((a) => a.unlocked).length;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            tr.healthUnlocked(unlocked, list.length),
            style: context.type.label,
          ),
          const SizedBox(height: 12),
          for (var i = 0; i < list.length; i += 2)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var j = i; j < i + 2; j++) ...[
                      if (j > i) const SizedBox(width: 12),
                      Expanded(
                        child: j < list.length
                            ? _tile(context, list, j)
                            : const SizedBox(),
                      ),
                    ],
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
