import '../../profile/domain/profile.dart';
import '../../progress/domain/progress.dart';
import '../../../l10n/tr.dart';

/// Текст, которым пользователь делится с близкими, чтобы получить поддержку.
String buildShareText(Profile p, ProgressSnapshot s) {
  final lines = <String>[];
  if (!s.started) {
    lines.add(tr.shSoon);
  } else {
    final d = s.smokeFree.inDays;
    lines.add(
      s.streakActive && d > 0 ? tr.shDays(d) : tr.shOnWay(s.daysInProgram),
    );
    lines.add(tr.shStats(s.cigsAvoided, p.money(s.moneySaved)));
    lines.add(tr.shAsk);
  }
  lines.add('#NoSmoke');
  return lines.join('\n');
}
