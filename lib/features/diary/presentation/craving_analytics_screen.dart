import 'package:flutter/cupertino.dart';

import '../../../app/session.dart';
import '../../../core/ui/app_colors.dart';
import '../../../core/ui/app_progress_bar.dart';
import '../../../core/ui/app_section.dart';
import '../../../core/ui/app_type.dart';
import '../../../core/ui/large_title_page.dart';
import '../../../core/utils/formatters.dart';
import '../../../l10n/tr.dart';
import '../../plan/domain/entitlements.dart';
import '../../plan/presentation/paywall_screen.dart';
import '../domain/craving_analytics.dart';
import '../domain/craving_entry.dart';

/// Открывает подробную аналитику (NoSmoke+): без подписки сначала пейвол.
Future<void> openCravingAnalytics(BuildContext context, Session session) async {
  if (!await requirePremium(
    context,
    session.plan,
    PremiumFeature.cravingAnalytics,
  )) {
    return;
  }
  if (!context.mounted) return;
  await Navigator.of(context).push<void>(
    CupertinoPageRoute(
      fullscreenDialog: true,
      builder: (_) => CravingAnalyticsScreen(entries: session.diary.entries),
    ),
  );
}

List<String> get _weekdays => [
  tr.wd1,
  tr.wd2,
  tr.wd3,
  tr.wd4,
  tr.wd5,
  tr.wd6,
  tr.wd7,
];

String _partLabel(DayPart p) => switch (p) {
  DayPart.night => tr.caNight,
  DayPart.morning => tr.caMorning,
  DayPart.day => tr.caDay,
  DayPart.evening => tr.caEvening,
};

class CravingAnalyticsScreen extends StatelessWidget {
  const CravingAnalyticsScreen({super.key, required this.entries, this.now});

  final List<CravingEntry> entries;

  /// Для тестов: фиксированное «сейчас».
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final t = context.type;
    final a = computeAnalytics(entries, now ?? DateTime.now());
    final missing = minEntriesForAnalytics - a.total;
    return ModalPage(
      title: tr.caTitle,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
        children: missing > 0
            ? [
                Text(
                  tr.caNeedMore(missing),
                  key: const Key('ca-need-more'),
                  style: t.headline.copyWith(fontSize: 19),
                ),
              ]
            : [
                _Summary(a),
                _MapSection(a),
                _TriggersSection(a),
                _HelpersSection(a),
                _TrendSection(a),
              ],
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary(this.a);

  final CravingAnalytics a;

  @override
  Widget build(BuildContext context) {
    final t = context.type;
    Widget stat(String value, String label, Key key) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value, key: key, style: t.numeral.copyWith(fontSize: 40)),
          const SizedBox(height: 2),
          Text(label, style: t.label),
        ],
      ),
    );
    return Row(
      children: [
        stat('${a.total}', tr.caCravings, const Key('ca-total')),
        stat(
          '${(a.winRate! * 100).round()}%',
          tr.caPassed,
          const Key('ca-win-rate'),
        ),
      ],
    );
  }
}

class _MapSection extends StatelessWidget {
  const _MapSection(this.a);

  final CravingAnalytics a;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.type;
    final letters = tr.weekLetters.split(',');
    final max = a.gridMax;
    final risk = a.riskiestWeekday == null
        ? tr.caMapEmpty
        : tr.caRiskiest(
            '${_weekdays[a.riskiestWeekday! - 1]}, '
            '${_partLabel(a.riskiestPart!).toLowerCase()}',
          );
    return AppSection(
      padding: const EdgeInsets.only(top: 28),
      header: tr.caMap,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 14),
          child: Column(
            children: [
              Row(
                children: [
                  const SizedBox(width: 64),
                  for (final l in letters)
                    Expanded(
                      child: Text(
                        l,
                        textAlign: TextAlign.center,
                        style: t.caption,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 6),
              for (final p in DayPart.values)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 64,
                        child: Text(
                          _partLabel(p),
                          style: t.caption,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      for (var d = 0; d < 7; d++)
                        Expanded(
                          child: _Cell(
                            value: a.grid[d][p.index],
                            max: max,
                            label: '${_weekdays[d]}, ${_partLabel(p)}',
                            color: c.accent,
                            empty: c.fill,
                          ),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Text(risk, key: const Key('ca-riskiest'), style: t.body),
        ),
      ],
    );
  }
}

class _Cell extends StatelessWidget {
  const _Cell({
    required this.value,
    required this.max,
    required this.label,
    required this.color,
    required this.empty,
  });

  final int value;
  final int max;
  final String label;
  final Color color;
  final Color empty;

  @override
  Widget build(BuildContext context) => Semantics(
    label: '$label: $value',
    child: Container(
      height: 32,
      margin: const EdgeInsets.symmetric(horizontal: 2),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(6),
        color: value == 0
            ? empty
            : color.withValues(alpha: 0.2 + 0.8 * value / max),
      ),
    ),
  );
}

class _TriggersSection extends StatelessWidget {
  const _TriggersSection(this.a);

  final CravingAnalytics a;

  @override
  Widget build(BuildContext context) {
    if (a.triggers.isEmpty) return const SizedBox.shrink();
    final c = context.colors;
    final t = context.type;
    final hardest = a.hardestTrigger;
    return AppSection(
      padding: const EdgeInsets.only(top: 28),
      header: tr.caTriggers,
      children: [
        for (final s in a.triggers)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(s.trigger.label, style: t.bodyStrong),
                const SizedBox(height: 2),
                Text(
                  tr.caTriggerSub(
                    s.count,
                    (s.winRate * 100).round(),
                    formatDecimal1(s.avgIntensity),
                  ),
                  style: t.callout,
                ),
                const SizedBox(height: 8),
                AppProgressBar(value: s.winRate, color: c.positive),
              ],
            ),
          ),
        if (hardest != null)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Text(
              tr.caHardest(hardest.trigger.label.toLowerCase()),
              key: const Key('ca-hardest'),
              style: t.body,
            ),
          ),
      ],
    );
  }
}

class _HelpersSection extends StatelessWidget {
  const _HelpersSection(this.a);

  final CravingAnalytics a;

  @override
  Widget build(BuildContext context) {
    final t = context.type;
    return AppSection(
      padding: const EdgeInsets.only(top: 28),
      header: tr.caHelpers,
      children: a.helpers.isEmpty
          ? [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: Text(tr.caNoHelpers, style: t.callout),
              ),
            ]
          : [
              for (final h in a.helpers.take(5))
                AppRow(
                  title: copingLabel(h.helper),
                  trailing: Text(tr.caHelperTimes(h.count), style: t.callout),
                ),
            ],
    );
  }
}

class _TrendSection extends StatelessWidget {
  const _TrendSection(this.a);

  final CravingAnalytics a;

  @override
  Widget build(BuildContext context) {
    final t = context.type;
    String value(WeekStat w) => w.avgIntensity == null
        ? '0'
        : tr.caWeekValue(w.count, formatDecimal1(w.avgIntensity!));
    final now = a.thisWeek.count;
    final before = a.lastWeek.count;
    final verdict = before == 0 && now == 0
        ? null
        : now < before
        ? tr.caTrendDown
        : now > before
        ? tr.caTrendUp
        : tr.caTrendSame;
    return AppSection(
      padding: const EdgeInsets.only(top: 28),
      header: tr.caTrend,
      children: [
        AppRow(
          title: tr.caThisWeek,
          trailing: Text(value(a.thisWeek), style: t.bodyStrong),
        ),
        AppRow(
          title: tr.caLastWeek,
          trailing: Text(value(a.lastWeek), style: t.bodyStrong),
        ),
        if (verdict != null)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Text(verdict, key: const Key('ca-trend'), style: t.body),
          ),
      ],
    );
  }
}
