import 'package:flutter/cupertino.dart';

import '../../../app/session.dart';
import '../../../core/ui/app_button.dart';
import '../../../core/ui/app_colors.dart';
import '../../../core/ui/app_section.dart';
import '../../../core/ui/app_type.dart';
import '../../../core/ui/large_title_page.dart';
import '../../../core/utils/plural.dart';
import '../../../l10n/tr.dart';
import '../../plan/domain/entitlements.dart';
import '../../plan/presentation/paywall_screen.dart';
import '../domain/program.dart';
import '../domain/program_days.dart';

bool _premium(Session s) => s.plan.can(PremiumFeature.program);

/// Карточка дня на главной. Первые 3 дня бесплатно, дальше — NoSmoke+.
class ProgramCard extends StatelessWidget {
  const ProgramCard({super.key, required this.session, required this.now});

  final Session session;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final s = session;
    final t = context.type;
    final c = context.colors;
    final today = programDay(s.profile, now);
    if (today < 1) return const SizedBox.shrink();
    final allRow = AppRow(
      key: const Key('program-all'),
      title: tr.pgAll,
      subtitle: tr.pgProgress(s.program.done.length),
      trailing: Icon(
        CupertinoIcons.chevron_right,
        size: 16,
        color: c.inkTertiary,
      ),
      onTap: () => openProgram(context, s),
    );
    if (today > programLength) {
      return AppSection(
        header: tr.pgTitle,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Text(tr.pgFinished, style: t.headline),
          ),
          allRow,
        ],
      );
    }
    final (title, body) = programDays[today - 1];
    final open = programDayOpen(today, today, premium: _premium(s));
    final done = s.program.done.contains(today);
    return AppSection(
      header: tr.pgDay(today),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, key: const Key('program-title'), style: t.headline),
              if (open) ...[
                const SizedBox(height: 6),
                Text(body, style: t.body),
              ],
              const SizedBox(height: 14),
              if (!open)
                AppButton(
                  key: const Key('program-unlock'),
                  label: tr.pgOpenDay,
                  icon: CupertinoIcons.lock_open,
                  style: AppButtonStyle.outlined,
                  onPressed: () =>
                      requirePremium(context, s.plan, PremiumFeature.program),
                )
              else
                AppButton(
                  key: const Key('program-done'),
                  label: done ? tr.pgDoneMark : tr.pgDone,
                  icon: done
                      ? CupertinoIcons.checkmark_alt
                      : CupertinoIcons.circle,
                  // Главное действие на экране — SOS, поэтому без заливки.
                  style: AppButtonStyle.outlined,
                  onPressed: () => s.program.toggle(today),
                ),
            ],
          ),
        ),
        allRow,
      ],
    );
  }
}

Future<void> openProgram(BuildContext context, Session s) =>
    Navigator.of(context).push<void>(
      CupertinoPageRoute(
        fullscreenDialog: true,
        builder: (_) => ProgramScreen(session: s),
      ),
    );

class ProgramScreen extends StatelessWidget {
  const ProgramScreen({super.key, required this.session, this.now});

  final Session session;
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final s = session;
    final c = context.colors;
    final t = context.type;
    final today = programDay(s.profile, now ?? DateTime.now());
    return ModalPage(
      title: tr.pgTitle,
      child: ListenableBuilder(
        listenable: Listenable.merge([s.program, s.plan]),
        builder: (context, _) => ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            if (today < 1)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(tr.pgBefore, style: t.callout),
              ),
            AppSection(
              padding: const EdgeInsets.only(top: 12),
              children: [
                for (var d = 1; d <= programLength; d++)
                  _DayRow(
                    day: d,
                    today: today,
                    premium: _premium(s),
                    done: s.program.done.contains(d),
                    onTap: () async {
                      if (d > today) return;
                      if (!programDayOpen(d, today, premium: _premium(s)) &&
                          !await requirePremium(
                            context,
                            s.plan,
                            PremiumFeature.program,
                          )) {
                        return;
                      }
                      await s.program.toggle(d);
                    },
                    color: c,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DayRow extends StatelessWidget {
  const _DayRow({
    required this.day,
    required this.today,
    required this.premium,
    required this.done,
    required this.onTap,
    required this.color,
  });

  final int day;
  final int today;
  final bool premium;
  final bool done;
  final VoidCallback onTap;
  final AppColors color;

  @override
  Widget build(BuildContext context) {
    final t = context.type;
    final (title, body) = programDays[day - 1];
    final future = day > today;
    final open = programDayOpen(day, today, premium: premium);
    final wait = day - today;
    return AppRow(
      key: Key('program-day-$day'),
      leading: SizedBox(
        width: 28,
        child: done
            ? Icon(CupertinoIcons.checkmark_alt, color: color.positive)
            : Text('$day', style: t.label),
      ),
      title: title,
      subtitle: future
          ? tr.pgOpensIn(wait, daysWord(wait))
          : open
          ? body
          : 'NoSmoke+',
      dimmed: future,
      onTap: future ? null : onTap,
    );
  }
}
