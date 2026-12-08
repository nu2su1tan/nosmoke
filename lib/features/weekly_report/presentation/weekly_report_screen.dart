import 'package:flutter/cupertino.dart';

import '../../../app/session.dart';
import '../../../core/ui/app_button.dart';
import '../../../core/ui/app_colors.dart';
import '../../../core/ui/app_progress_bar.dart';
import '../../../core/ui/app_section.dart';
import '../../../core/ui/app_type.dart';
import '../../../core/ui/large_title_page.dart';
import '../../../core/utils/formatters.dart';
import '../../plan/domain/entitlements.dart';
import '../../plan/presentation/paywall_screen.dart';
import '../../../core/services/analytics_service.dart';
import '../../progress/domain/week.dart';
import '../../progress/presentation/share_card.dart';
import '../domain/weekly_report.dart';
import 'weekly_share_card.dart';
import '../../../l10n/tr.dart';
import '../../diary/domain/craving_entry.dart';

Future<void> openWeeklyReport(BuildContext context, Session session) async {
  if (!await requirePremium(
    context,
    session.plan,
    PremiumFeature.weeklyReport,
  )) {
    return;
  }
  if (!context.mounted) return;
  await Navigator.of(context).push<void>(
    CupertinoPageRoute(
      fullscreenDialog: true,
      builder: (_) => WeeklyReportScreen(session: session),
    ),
  );
}

class WeeklyReportScreen extends StatelessWidget {
  const WeeklyReportScreen({super.key, required this.session, this.now});

  final Session session;

  /// Для тестов: фиксированное «сейчас».
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final s = session;
    final t = context.type;
    final c = context.colors;
    final at = now ?? DateTime.now();
    final r = buildWeeklyReport(
      s.profile,
      s.relapses.items,
      s.diary.entries,
      s.smoked.items,
      at,
    );
    final range = '${formatDate(r.from)} — ${formatDate(r.to)}';
    return ModalPage(
      title: tr.wrTitle,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
        children: [
          Text(range, style: t.label),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                '${r.cleanDays}',
                key: const Key('report-clean-days'),
                style: t.display.copyWith(fontSize: 96),
              ),
              Text(
                tr.wrOf(r.daysInWindow),
                style: t.headline.copyWith(color: c.inkSecondary),
              ),
            ],
          ),
          Text(tr.wrCleanDays, style: t.label),
          const SizedBox(height: 8),
          AppProgressBar(
            value: r.daysInWindow == 0 ? 0 : r.cleanDays / r.daysInWindow,
          ),
          AppSection(
            padding: const EdgeInsets.only(top: 28),
            children: [
              _Row(tr.wrAvoided, '${r.cigsAvoided}'),
              _Row(tr.wrSaved, s.profile.money(r.moneySaved)),
              _Row(
                tr.wrCravings,
                r.cravings == 0 ? '—' : tr.wrOfPair(r.overcame, r.cravings),
              ),
              if (r.relapses > 0) _Row(tr.wrRelapses, '${r.relapses}'),
              if (r.hardestWeekdayName != null)
                _Row(tr.wrHardestDay, r.hardestWeekdayName!),
              if (r.topTrigger != null)
                _Row(tr.wrTopTrigger, r.topTrigger!.label),
              if (r.topHelper != null)
                _Row(tr.wrTopHelper, copingLabel(r.topHelper!)),
            ],
          ),
          AppSection(
            padding: const EdgeInsets.only(top: 24),
            header: tr.wrNextWeek,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: Text(
                  r.suggestion,
                  style: t.headline.copyWith(fontSize: 19),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          AppButton(
            label: tr.wrShareBtn,
            icon: CupertinoIcons.share,
            // Картинка, а не голый текст: её можно выложить в сторис.
            onPressed: () => showImageShareSheet(
              context,
              title: tr.wrTitle,
              card: WeeklyShareCard(
                profile: s.profile,
                report: r,
                days: computeWeek(s.profile, s.relapses.items, at),
              ),
              sharer: s.services.sharer,
              caption: tr.wrCardCaption,
              onShare: () =>
                  s.services.analytics.log(Ev.shareCard, {'kind': 'weekly'}),
            ),
          ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final t = context.type;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        children: [
          Expanded(child: Text(label, style: t.body)),
          Text(value, style: t.bodyStrong),
        ],
      ),
    );
  }
}
