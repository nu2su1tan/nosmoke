import '../../../core/utils/formatters.dart';
import '../../../l10n/tr.dart';
import '../../diary/domain/craving_analytics.dart';
import '../../diary/domain/craving_entry.dart';
import '../../profile/domain/profile.dart';
import '../../progress/domain/progress.dart';
import '../../relapse/domain/relapse.dart';
import '../../smoked/domain/smoked_entry.dart';

/// Раздел отчёта: заголовок и строки «показатель — значение».
class ReportSection {
  const ReportSection(this.title, this.rows);

  final String title;
  final List<(String, String)> rows;
}

class DoctorReport {
  const DoctorReport({required this.createdAt, required this.sections});

  final DateTime createdAt;
  final List<ReportSection> sections;
}

/// За сколько последних дней считаются срывы и тяга.
const reportWindowDays = 30;

/// Сводка для врача: стаж, способ отказа, прогресс, срывы и тяга за 30 дней.
/// Только факты из записей, без оценок.
DoctorReport buildDoctorReport(
  Profile p,
  List<Relapse> relapses,
  List<CravingEntry> diary,
  List<SmokedEntry> smoked,
  DateTime now,
) {
  final snap = computeProgress(p, relapses, now, smoked: smoked);
  final today = dateOnly(now);
  final from = DateTime(
    today.year,
    today.month,
    today.day - reportWindowDays + 1,
  );
  bool recent(DateTime t) => !t.isBefore(from) && !t.isAfter(now);

  final rel30 = relapses.where((r) => recent(r.at)).toList();
  final lastRelapse = relapses.isEmpty
      ? null
      : relapses.map((r) => r.at).reduce((a, b) => a.isAfter(b) ? a : b);

  final cravings = diary.where((e) => recent(e.at)).toList();
  final a = computeAnalytics(cravings, now);
  final strength = cravings.isEmpty
      ? null
      : cravings.fold<int>(0, (s, e) => s + e.intensity) / cravings.length;
  final dash = '—';

  String when() {
    if (a.riskiestWeekday == null) return dash;
    final wd = [tr.wd1, tr.wd2, tr.wd3, tr.wd4, tr.wd5, tr.wd6, tr.wd7];
    final part = switch (a.riskiestPart!) {
      DayPart.night => tr.caNight,
      DayPart.morning => tr.caMorning,
      DayPart.day => tr.caDay,
      DayPart.evening => tr.caEvening,
    };
    return '${wd[a.riskiestWeekday! - 1]}, ${part.toLowerCase()}';
  }

  final weekFrom = DateTime(today.year, today.month, today.day - 6);
  final smokedWeek = smoked.where(
    (e) => !e.at.isBefore(weekFrom) && !e.at.isAfter(now),
  );

  return DoctorReport(
    createdAt: now,
    sections: [
      ReportSection(tr.drBefore, [
        (tr.drYears, '${p.yearsSmoking} ${tr.yearsUnit(p.yearsSmoking)}'),
        (tr.drPerDay, '${p.cigsPerDay}'),
        (
          tr.drMode,
          p.quitMode == QuitMode.cold ? tr.onbModeCold : tr.onbModeGradual,
        ),
        (tr.drStart, formatFullDate(p.quitDate)),
      ]),
      ReportSection(tr.drProgress, [
        (tr.drCleanDays, '${snap.cleanDays}'),
        (tr.drStreak, formatSpan(snap.smokeFree)),
        (tr.drBest, formatSpan(snap.bestStreak)),
        (tr.drAvoided, '${snap.cigsAvoided}'),
        if (p.quitMode == QuitMode.gradual)
          (tr.drSmokedWeek, formatDecimal1(smokedWeek.length / 7)),
      ]),
      ReportSection(tr.drRelapses, [
        (tr.drRelTotal, '${relapses.length}'),
        (tr.drRelRecent(reportWindowDays), '${rel30.length}'),
        (
          tr.drRelCigs(reportWindowDays),
          '${rel30.fold<int>(0, (s, r) => s + r.count)}',
        ),
        (
          tr.drRelLast,
          lastRelapse == null ? dash : formatFullDate(lastRelapse),
        ),
      ]),
      ReportSection(tr.drCravings(reportWindowDays), [
        (tr.drCravCount, '${cravings.length}'),
        (
          tr.drCravPassed,
          a.winRate == null ? dash : '${(a.winRate! * 100).round()}%',
        ),
        (tr.drCravStrength, strength == null ? dash : formatDecimal1(strength)),
        (
          tr.drCravTriggers,
          a.triggers.isEmpty
              ? dash
              : a.triggers.take(3).map((t) => t.trigger.label).join(', '),
        ),
        (tr.drCravWhen, when()),
      ]),
    ],
  );
}
