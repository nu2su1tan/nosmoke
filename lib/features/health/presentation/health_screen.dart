import 'package:flutter/cupertino.dart';

import '../../../core/ui/app_colors.dart';
import '../../../core/ui/app_progress_bar.dart';
import '../../../core/ui/app_segmented.dart';
import '../../../core/ui/app_type.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/ui/large_title_page.dart';
import '../../../core/widgets/tick_builder.dart';
import '../../../app/session.dart';
import '../../health_data/presentation/health_metrics_tab.dart';
import '../../progress/domain/progress.dart';
import '../domain/health_milestones.dart';
import '../../../l10n/tr.dart';

/// Два раздела под сегмент-переключателем: таймлайн здоровья и показатели
/// из Apple Health / Health Connect. Достижения — на вкладке «Награды».
class HealthScreen extends StatefulWidget {
  const HealthScreen({super.key, required this.session});

  final Session session;

  @override
  State<HealthScreen> createState() => _HealthScreenState();
}

class _HealthScreenState extends State<HealthScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final s = widget.session;
    return LargeTitlePage(
      title: tr.healthTitle,
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
            child: AppSegmented(
              labels: [tr.healthTabTimeline, tr.healthTabMetrics],
              index: _tab,
              onChanged: (i) {
                setState(() => _tab = i);
                if (i == 1) s.healthData.refresh(s.profile.quitDate);
              },
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: _tab == 1
              ? HealthMetricsTab(
                  health: s.healthData,
                  plan: s.plan,
                  quitDate: s.profile.quitDate,
                )
              : ListenableBuilder(
                  listenable: Listenable.merge([s.relapses, s.smoked]),
                  builder: (context, _) => TickBuilder(
                    interval: const Duration(seconds: 30),
                    builder: (context, now) =>
                        _Timeline(s: s.progressNow(now), now: now),
                  ),
                ),
        ),
      ],
    );
  }
}

class _Timeline extends StatelessWidget {
  const _Timeline({required this.s, required this.now});

  final ProgressSnapshot s;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.type;
    final next = nextMilestone(s.smokeFree);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!s.streakActive) ...[
            Text(tr.healthTimelineLater, style: t.callout),
            const SizedBox(height: 16),
          ],
          for (var i = 0; i < healthMilestones.length; i++)
            _TimelineItem(
              m: healthMilestones[i],
              done: s.smokeFree >= healthMilestones[i].after,
              isNext: identical(healthMilestones[i], next) && s.streakActive,
              isLast: i == healthMilestones.length - 1,
              progress: milestoneProgress(s.smokeFree),
              reachedAt: now
                  .subtract(s.smokeFree)
                  .add(healthMilestones[i].after),
              colors: c,
            ),
        ],
      ),
    );
  }
}

class _TimelineItem extends StatelessWidget {
  const _TimelineItem({
    required this.m,
    required this.done,
    required this.isNext,
    required this.isLast,
    required this.progress,
    required this.reachedAt,
    required this.colors,
  });

  final HealthMilestone m;
  final bool done;
  final bool isNext;
  final bool isLast;
  final double progress;

  /// Когда веха пройдена (имеет смысл только при [done]).
  final DateTime reachedAt;
  final AppColors colors;

  @override
  Widget build(BuildContext context) {
    final t = context.type;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 28,
            child: Column(
              children: [
                const SizedBox(height: 4),
                Container(
                  key: Key('milestone-${done ? 'done' : 'todo'}'),
                  width: 18,
                  height: 18,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: done ? colors.positive : colors.bg,
                    border: Border.all(
                      color: done
                          ? colors.positive
                          : (isNext ? colors.ink : colors.hairline),
                      width: 1.5,
                    ),
                  ),
                  child: done
                      ? Icon(
                          CupertinoIcons.checkmark_alt,
                          size: 13,
                          color: colors.bg,
                        )
                      : null,
                ),
                if (!isLast)
                  Expanded(child: Container(width: 1, color: colors.hairline)),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    m.title,
                    style: t.headline.copyWith(
                      color: done || isNext ? colors.ink : colors.inkTertiary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    m.description,
                    style: t.callout.copyWith(
                      color: done || isNext
                          ? colors.inkSecondary
                          : colors.inkTertiary,
                    ),
                  ),
                  if (done) ...[
                    const SizedBox(height: 4),
                    Text(
                      tr.healthReachedOn(formatDayMonth(reachedAt)),
                      style: t.caption.copyWith(color: colors.positive),
                    ),
                  ],
                  if (isNext) ...[
                    const SizedBox(height: 12),
                    AppProgressBar(value: progress),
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
