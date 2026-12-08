import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../app/session.dart';
import '../../../core/ui/app_banner.dart';
import '../../../core/ui/app_button.dart';
import '../../../core/ui/app_colors.dart';
import '../../../core/ui/app_progress_bar.dart';
import '../../../core/ui/app_section.dart';
import '../../../core/ui/app_type.dart';
import '../../../core/ui/large_title_page.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/plural.dart';
import '../../../core/widgets/tick_builder.dart';
import '../../diary/domain/diary_insights.dart';
import '../../goals/presentation/goal_sheet.dart';
import '../../goals/presentation/goals_screen.dart';
import '../../../app/features.dart';
import '../../coach/domain/coach.dart';
import '../../coach/presentation/coach_screen.dart';
import '../../program/presentation/program_widgets.dart';
import '../../voice/presentation/voice_widgets.dart';
import '../../health/domain/health_milestones.dart';
import '../../plan/domain/maintenance.dart';
import '../../profile/domain/profile.dart';
import '../../relapse/presentation/relapse_sheet.dart';
import '../../sos/presentation/sos_screen.dart';
import '../../weekly_report/presentation/weekly_report_screen.dart';
import '../domain/progress.dart';
import '../domain/week.dart';
import '../../../l10n/tr.dart';
import 'share_card.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key, required this.session});

  final Session session;

  @override
  Widget build(BuildContext context) {
    final s = session;
    return ListenableBuilder(
      listenable: Listenable.merge([
        s.relapses,
        s.smoked,
        s.diary,
        s.goals,
        s.plans,
        s.voice,
        s.program,
        s.plan,
        s.supporters,
        s.settings,
      ]),
      builder: (context, _) => TickBuilder(
        builder: (context, now) {
          final snap = s.progressNow(now);
          final profile = s.profile;
          final t = context.type;
          final risk = upcomingRisk(
            s.diary.insights,
            now,
            plan: s.plans.forTrigger(s.diary.insights.topTrigger)?.actionInline,
          );
          final unread = s.supporters.unread;
          final inRamp = snap.started && !snap.streakActive;
          return LargeTitlePage(
            title: tr.progToday,
            bottomPadding: 24,
            slivers: [
              SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
                      child: Text(formatLongDate(now), style: t.label),
                    ),
                    _Hero(
                      profile: profile,
                      s: snap,
                      now: now,
                      smoked: s.smoked.countOn(now),
                      limit: s.settings.dailyLimit,
                    ),
                    if (risk != null)
                      AppBanner(
                        accent: true,
                        title: risk.title,
                        body: risk.body,
                        onTap: () => _openSos(context),
                      ),
                    if (unread.isNotEmpty)
                      AppBanner(
                        title: '${unread.first.nick}: «${unread.first.text}»',
                        body: unread.length > 1
                            ? tr.progMoreMessages(unread.length - 1)
                            : tr.progMessageFromLoved,
                        onClose: s.supporters.markRead,
                      ),
                    if (isMaintenance(snap)) _MaintenanceCard(now: now),
                    if (snap.started) _Stats(s: snap, profile: profile),
                    if (inRamp) _SmokedButton(session: s, now: now),
                    _WeekStrip(
                      days: computeWeek(profile, s.relapses.items, now),
                    ),
                    if (snap.started && snap.streakActive)
                      _NextMilestone(s: snap),
                    ProgramCard(session: s, now: now),
                    if (snap.started) _GoalSection(session: s),
                    AppSection(
                      header: tr.yourReason,
                      children: [
                        if (profile.motivationText.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            child: Text(
                              '«${profile.motivationText}»',
                              style: t.headline,
                            ),
                          ),
                        if (s.voice.message != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 6, bottom: 4),
                            child: VoicePlayButton(voice: s.voice),
                          ),
                        AppRow(
                          key: const Key('voice-row'),
                          title: tr.vcRow,
                          subtitle: s.voice.message == null
                              ? tr.vcRowSub
                              : tr.vcRecordedOn(
                                  formatDayMonth(s.voice.message!.recordedAt),
                                ),
                          leading: const Icon(CupertinoIcons.mic, size: 22),
                          trailing: const _Chevron(),
                          onTap: () => openVoiceSheet(context, s),
                        ),
                      ],
                    ),
                    AppSection(
                      header: tr.support,
                      children: [
                        // Коуч отвечает через сервер NoSmoke.
                        if ((communityEnabled || s.account.connected) &&
                            coachAvailableIn(deviceCountryCode()))
                          AppRow(
                            key: const Key('coach-row'),
                            title: tr.coRow,
                            subtitle: tr.coRowSub,
                            leading: const Icon(
                              CupertinoIcons.chat_bubble_2,
                              size: 22,
                            ),
                            trailing: const _Chevron(),
                            onTap: () => openCoach(context, s),
                          ),
                        if (snap.started)
                          AppRow(
                            title: tr.progWeeklyTitle,
                            subtitle: tr.progWeeklySub,
                            leading: const Icon(
                              CupertinoIcons.chart_bar,
                              size: 22,
                            ),
                            trailing: const _Chevron(),
                            onTap: () => openWeeklyReport(context, s),
                          ),
                        if (snap.started && snap.streakActive)
                          AppRow(
                            key: const Key('share-card-row'),
                            title: tr.shCardRow,
                            subtitle: tr.shCardRowSub,
                            leading: const Icon(CupertinoIcons.share, size: 22),
                            trailing: const _Chevron(),
                            onTap: () => showShareCard(context, s),
                          ),
                      ],
                    ),
                    if (snap.started)
                      Padding(
                        padding: const EdgeInsets.only(top: 16),
                        child: Center(
                          child: AppButton(
                            label: tr.progRelapseBtn,
                            style: AppButtonStyle.text,
                            expand: false,
                            onPressed: () => showRelapseSheet(
                              context,
                              profile: profile,
                              relapses: s.relapses,
                              smoked: s.smoked.items,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
            bottom: _SosBar(
              alert: risk != null,
              onPressed: () => _openSos(context),
            ),
          );
        },
      ),
    );
  }

  void _openSos(BuildContext context) => openSos(context, session: session);
}

class _Chevron extends StatelessWidget {
  const _Chevron();

  @override
  Widget build(BuildContext context) => Icon(
    CupertinoIcons.chevron_right,
    size: 14,
    color: context.colors.inkTertiary,
  );
}

/// Режим закрепления: 90+ дней без срывов.
class _MaintenanceCard extends StatelessWidget {
  const _MaintenanceCard({required this.now});

  final DateTime now;

  @override
  Widget build(BuildContext context) {
    // Совет меняется раз в день и не повторяется подряд.
    final tip =
        maintenanceTips[daysBetween(DateTime(2026), now) %
            maintenanceTips.length];
    return AppBanner(title: tr.progMaintenance(tip.title), body: tip.body);
  }
}

/// Кнопка «Я выкурил(а) ещё одну» в режиме постепенного отказа: уменьшает
/// число в блоке «Лимит на сегодня».
class _SmokedButton extends StatelessWidget {
  const _SmokedButton({required this.session, required this.now});

  final Session session;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final t = context.type;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
      child: Row(
        children: [
          AppButton(
            label: tr.progSmokedOne,
            style: AppButtonStyle.outlined,
            compact: true,
            expand: false,
            onPressed: () => session.smoked.add(),
          ),
          const Spacer(),
          if (session.smoked.countOn(now) > 0)
            CupertinoButton(
              padding: EdgeInsets.zero,
              minimumSize: Size.zero,
              onPressed: () => session.smoked.undoLastOn(now),
              child: Text(tr.undo, style: t.callout),
            ),
        ],
      ),
    );
  }
}

/// Цель накопления.
class _GoalSection extends StatelessWidget {
  const _GoalSection({required this.session});

  final Session session;

  @override
  Widget build(BuildContext context) {
    final t = context.type;
    final c = context.colors;
    final w = sessionWallet(session);
    final allRow = w.active.length > 1 || w.bought.isNotEmpty
        ? AppRow(
            key: const Key('goals-all'),
            title: tr.goalsAll,
            subtitle: w.active.length > 1
                ? tr.goalsAllSub(w.active.length - 1)
                : null,
            leading: const Icon(CupertinoIcons.square_stack_3d_up, size: 22),
            trailing: const _Chevron(),
            onTap: () => openGoals(context, session),
          )
        : null;
    if (w.active.isEmpty) {
      return AppSection(
        header: tr.goalHeader,
        children: [
          AppRow(
            title: tr.goalSet,
            subtitle: tr.goalSetSub,
            leading: const Icon(CupertinoIcons.flag, size: 22),
            trailing: const _Chevron(),
            onTap: () => addGoal(context, session),
          ),
          ?allRow,
        ],
      );
    }
    final goal = w.active.first;
    final status = w.statuses.first;
    return AppSection(
      header: tr.goalHeader,
      children: [
        AppRow(
          title: goal.title,
          trailing: const _Chevron(),
          onTap: () => showGoalSheet(
            context,
            session,
            goal: goal,
            reached: status.reached,
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppProgressBar(
                value: status.fraction,
                color: status.reached ? c.positive : null,
              ),
              const SizedBox(height: 8),
              Text(
                status.reached
                    ? tr.goalReached(session.profile.money(goal.target))
                    : goalStatusText(session, goal, status),
                style: t.callout,
              ),
            ],
          ),
        ),
        allRow ??
            AppRow(
              key: const Key('goals-add-more'),
              title: tr.goalsAdd,
              leading: const Icon(CupertinoIcons.plus, size: 22),
              trailing: const _Chevron(),
              onTap: () => addGoal(context, session),
            ),
      ],
    );
  }
}

/// Закреплённая внизу кнопка SOS.
class _SosBar extends StatelessWidget {
  const _SosBar({required this.onPressed, this.alert = false});

  final VoidCallback onPressed;

  /// Скоро опасное время: кнопка красная. В остальное время она спокойная,
  /// чтобы не держать человека в постоянной тревоге.
  final bool alert;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.bg,
        border: Border(top: BorderSide(color: c.hairline, width: 0.5)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
        child: AppButton(
          height: 48,
          label: tr.sosButton,
          icon: CupertinoIcons.exclamationmark_circle_fill,
          style: alert ? AppButtonStyle.danger : AppButtonStyle.outlined,
          iconColor: alert ? null : c.accent,
          onPressed: onPressed,
        ),
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({
    required this.profile,
    required this.s,
    required this.now,
    required this.smoked,
    this.limit,
  });

  final Profile profile;
  final ProgressSnapshot s;
  final DateTime now;

  /// Сколько выкурено сегодня (режим постепенного отказа).
  final int smoked;

  /// Свой лимит пользователя; null — по плану.
  final int? limit;

  @override
  Widget build(BuildContext context) {
    final t = context.type;
    final c = context.colors;
    var over = false;

    late final String caption;
    late final String big;
    late final String unit;
    String? clock;
    late final String small;
    if (!s.started) {
      caption = tr.progBeforeStart;
      final left = daysBetween(now, profile.quitDate);
      big = '$left';
      unit = daysWord(left);
      small = tr.progStartOn(formatDate(profile.quitDate));
    } else if (s.streakActive) {
      caption = tr.progSmokeFree;
      // Срыв не обнуляет главное число: считаются все дни без сигарет.
      final d = s.cleanDays;
      big = '$d';
      unit = daysWord(d);
      clock = tr.progStreakNow(formatSpan(s.smokeFree));
      final best = s.bestStreak.inDays;
      small =
          tr.progDay(s.daysInProgram + 1) +
          (s.relapseCount > 0 && best > s.smokeFree.inDays
              ? tr.progBest(best, daysWord(best))
              : '');
    } else {
      caption = tr.progLimitToday;
      // Остаток лимита: уменьшается с каждой сигаретой, ниже нуля — красный.
      final left = (limit ?? profile.dailyLimit(now)) - smoked;
      over = left < 0;
      big = '$left';
      unit = tr.cigsUnit(left.abs());
      small = tr.progDayQuitOn(
        s.daysInProgram + 1,
        formatDate(profile.fullQuitDate),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(caption, style: t.label),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    big,
                    key: const Key('smoked-count'),
                    style: t.display.copyWith(color: over ? c.accent : null),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                unit,
                style: t.headline.copyWith(fontWeight: FontWeight.w500),
              ),
            ],
          ),
          if (clock != null) ...[
            const SizedBox(height: 12),
            Text(
              clock,
              key: const Key('streak-now'),
              style: t.bodyStrong.copyWith(
                fontFeatures: const [FontFeature.tabularFigures()],
                color: context.colors.inkSecondary,
              ),
            ),
          ],
          const SizedBox(height: 12),
          Text(small, style: t.callout),
        ],
      ),
    );
  }
}

/// Семь последних дней: заливка — день без срывов, красный — срыв.
class _WeekStrip extends StatelessWidget {
  const _WeekStrip({required this.days});

  final List<WeekDay> days;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.type;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(height: 1, color: c.hairline),
          const SizedBox(height: 14),
          Row(
            children: [
              for (final d in days)
                Expanded(
                  child: Semantics(
                    label:
                        '${formatLongDate(d.date)}: ${switch (d.state) {
                          DayState.clean => tr.dayClean,
                          DayState.relapse => tr.dayRelapse,
                          DayState.notStarted => tr.dayNotStarted,
                        }}',
                    child: Column(
                      children: [
                        Text(
                          d.letter,
                          style: t.label.copyWith(
                            color: d.isToday ? c.ink : c.inkSecondary,
                          ),
                        ),
                        const SizedBox(height: 10),
                        _DayDot(day: d),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          ExcludeSemantics(
            child: Wrap(
              spacing: 16,
              runSpacing: 4,
              children: [
                for (final (color, label) in [
                  (c.positive, tr.dayClean),
                  (c.accent, tr.dayRelapse),
                ])
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      StatusDot(color: color, size: 8),
                      const SizedBox(width: 6),
                      Flexible(child: Text(label, style: t.caption)),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DayDot extends StatelessWidget {
  const _DayDot({required this.day});

  final WeekDay day;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final fill = switch (day.state) {
      DayState.clean => c.positive,
      DayState.relapse => c.accent,
      DayState.notStarted => Colors.transparent,
    };
    return Container(
      key: Key('week-${day.state.name}${day.isToday ? '-today' : ''}'),
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: fill,
        border: day.state == DayState.notStarted
            ? Border.all(color: c.hairline, width: 1.2)
            : (day.isToday ? Border.all(color: c.bg, width: 3) : null),
        boxShadow: day.isToday && day.state != DayState.notStarted
            ? [BoxShadow(color: fill, spreadRadius: 2)]
            : null,
      ),
    );
  }
}

class _Stats extends StatelessWidget {
  const _Stats({required this.s, required this.profile});

  final ProgressSnapshot s;
  final Profile profile;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final life = s.lifeRegained;
    final lifeText = life.inDays >= 1
        ? tr.durDH(life.inDays, life.inHours % 24)
        : tr.durHM(life.inHours, life.inMinutes % 60);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
      child: Column(
        children: [
          Container(height: 1, color: c.hairline),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Stat(value: profile.money(s.moneySaved), label: tr.statSaved),
                VerticalDivider(width: 1, thickness: 0.5, color: c.hairline),
                _Stat(value: '${s.cigsAvoided}', label: tr.statAvoided),
                VerticalDivider(width: 1, thickness: 0.5, color: c.hairline),
                _Stat(value: lifeText, label: tr.statLife),
              ],
            ),
          ),
          const Hairline(),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final t = context.type;
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 16, 8, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(value, style: t.numeral.copyWith(fontSize: 26)),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: t.label.copyWith(
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NextMilestone extends StatelessWidget {
  const _NextMilestone({required this.s});

  final ProgressSnapshot s;

  @override
  Widget build(BuildContext context) {
    final t = context.type;
    final next = nextMilestone(s.smokeFree);
    return AppSection(
      header: next == null
          ? tr.progAllMilestones
          : tr.progNextMilestone(next.title),
      children: [
        if (next != null)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppProgressBar(value: milestoneProgress(s.smokeFree)),
                const SizedBox(height: 12),
                Text(next.description, style: t.callout),
              ],
            ),
          ),
      ],
    );
  }
}
