import 'package:flutter/cupertino.dart';

import '../../../app/session.dart';
import '../../../core/ui/app_button.dart';
import '../../../core/ui/app_colors.dart';
import '../../../core/ui/app_progress_bar.dart';
import '../../../core/ui/app_section.dart';
import '../../../core/ui/app_type.dart';
import '../../../core/ui/large_title_page.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/plural.dart';
import '../../../l10n/tr.dart';
import '../domain/savings_goal.dart';
import 'goal_sheet.dart';

Future<void> openGoals(BuildContext context, Session session) =>
    Navigator.of(context).push<void>(
      CupertinoPageRoute(
        fullscreenDialog: true,
        builder: (_) => GoalsScreen(session: session),
      ),
    );

/// Сэкономленное в одном месте: цели по очереди и купленное.
Wallet sessionWallet(Session s) {
  final snap = s.progressNow();
  return buildWallet(
    s.goals.goals,
    snap.moneySaved,
    snap.streakActive ? s.profile.dailyCost : 0,
  );
}

/// Текст прогресса цели: «1 200 сом из 5 000 сом · осталось примерно 3 дня».
String goalStatusText(Session s, SavingsGoal g, GoalStatus st) {
  final p = s.profile;
  if (st.reached) return tr.goalReachedBuy;
  return tr.goalProgress(p.money(st.collected), p.money(g.target)) +
      (st.daysLeft == null
          ? ''
          : tr.goalDaysLeft(st.daysLeft!, daysWord(st.daysLeft!)));
}

class GoalsScreen extends StatelessWidget {
  const GoalsScreen({super.key, required this.session});

  final Session session;

  @override
  Widget build(BuildContext context) {
    final s = session;
    final t = context.type;
    final c = context.colors;
    return ModalPage(
      title: tr.goalsTitle,
      child: ListenableBuilder(
        listenable: s.goals,
        builder: (context, _) {
          final w = sessionWallet(s);
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
            children: [
              Text(
                w.active.isEmpty && w.bought.isEmpty
                    ? tr.goalsEmpty
                    : tr.goalsIntro,
                style: t.callout,
              ),
              if (w.active.isNotEmpty)
                AppSection(
                  padding: const EdgeInsets.only(top: 20),
                  header: tr.goalsQueue,
                  children: [
                    for (var i = 0; i < w.active.length; i++)
                      GestureDetector(
                        key: Key('goals-active-$i'),
                        behavior: HitTestBehavior.opaque,
                        onTap: () => showGoalSheet(
                          context,
                          s,
                          goal: w.active[i],
                          reached: w.statuses[i].reached,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(w.active[i].title, style: t.bodyStrong),
                              const SizedBox(height: 8),
                              AppProgressBar(
                                value: w.statuses[i].fraction,
                                color: w.statuses[i].reached
                                    ? c.positive
                                    : null,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                goalStatusText(s, w.active[i], w.statuses[i]),
                                style: t.callout,
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              if (w.free > 0 && w.active.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(
                    tr.goalsFree(s.profile.money(w.free)),
                    style: t.caption,
                  ),
                ),
              const SizedBox(height: 16),
              AppButton(
                key: const Key('goals-add'),
                label: tr.goalsAdd,
                icon: CupertinoIcons.plus,
                style: AppButtonStyle.outlined,
                onPressed: () => addGoal(context, s),
              ),
              if (w.bought.isNotEmpty)
                AppSection(
                  padding: const EdgeInsets.only(top: 28),
                  header: tr.goalsBought,
                  children: [
                    for (final g in w.bought)
                      AppRow(
                        leading: Icon(
                          CupertinoIcons.checkmark_alt,
                          color: c.positive,
                          size: 22,
                        ),
                        title: g.title,
                        subtitle: tr.goalsBoughtOn(
                          s.profile.money(g.target),
                          formatDayMonth(g.boughtAt!),
                        ),
                      ),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      child: Text(
                        tr.goalsSpent(s.profile.money(w.spent)),
                        key: const Key('goals-spent'),
                        style: t.body,
                      ),
                    ),
                  ],
                ),
            ],
          );
        },
      ),
    );
  }
}
