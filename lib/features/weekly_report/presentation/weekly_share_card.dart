import 'package:flutter/widgets.dart';

import '../../../core/utils/formatters.dart';
import '../../../l10n/tr.dart';
import '../../profile/domain/profile.dart';
import '../../progress/domain/week.dart';
import '../domain/weekly_report.dart';

/// Итоги недели картинкой для сторис и чатов. Цвета заданы жёстко, чтобы
/// снимок выглядел одинаково в любой теме. Срывы и «тяжёлый день» сюда не
/// попадают: это личное, а карточка — про успехи.
class WeeklyShareCard extends StatelessWidget {
  const WeeklyShareCard({
    super.key,
    required this.profile,
    required this.report,
    required this.days,
  });

  final Profile profile;
  final WeeklyReport report;

  /// Семь дней недели для полоски точек.
  final List<WeekDay> days;

  static const _ink = Color(0xFF111111);
  static const _muted = Color(0xFF6B655E);
  static const _paper = Color(0xFFF6F3EC);
  static const _green = Color(0xFF1F8A4C);
  static const _red = Color(0xFFE3112B);
  static const _line = Color(0x33000000);

  @override
  Widget build(BuildContext context) {
    final r = report;
    return Container(
      width: 320,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: _paper,
        borderRadius: BorderRadius.circular(24),
      ),
      child: DefaultTextStyle(
        style: const TextStyle(
          color: _ink,
          fontSize: 16,
          decoration: TextDecoration.none,
          fontWeight: FontWeight.w500,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'NOSMOKE',
              style: TextStyle(
                letterSpacing: 3,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              tr.wrTitle,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 4),
            Text(
              '${formatDayMonth(r.from)} — ${formatDayMonth(r.to)}',
              style: const TextStyle(fontSize: 14, color: _muted),
            ),
            const SizedBox(height: 20),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  '${r.cleanDays}',
                  key: const Key('weekly-card-clean'),
                  style: const TextStyle(
                    fontSize: 96,
                    height: 1,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -4,
                  ),
                ),
                Text(
                  tr.wrOf(r.daysInWindow),
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    color: _muted,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              tr.wrCleanDays.toLowerCase(),
              style: const TextStyle(
                fontSize: 18,
                color: _green,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                for (final d in days)
                  Expanded(
                    child: Column(
                      children: [
                        Text(
                          d.letter,
                          style: const TextStyle(
                            fontSize: 12,
                            color: _muted,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          width: 18,
                          height: 18,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: switch (d.state) {
                              DayState.clean => _green,
                              DayState.relapse => _red,
                              DayState.notStarted => null,
                            },
                            border: d.state == DayState.notStarted
                                ? Border.all(color: _line, width: 1.2)
                                : null,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            Container(height: 1, color: _line),
            const SizedBox(height: 16),
            _Line(tr.wrAvoided, '${r.cigsAvoided}'),
            const SizedBox(height: 10),
            _Line(tr.wrSaved, profile.money(r.moneySaved)),
            if (r.cravings > 0) ...[
              const SizedBox(height: 10),
              _Line(tr.wrCravings, tr.wrOfPair(r.overcame, r.cravings)),
            ],
          ],
        ),
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(child: Text(label, style: const TextStyle(fontSize: 15))),
      const SizedBox(width: 12),
      Text(
        value,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
      ),
    ],
  );
}
