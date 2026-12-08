import '../../diary/domain/diary_insights.dart';
import '../../plans/domain/coping_plan.dart';
import '../../profile/domain/profile.dart';
import '../../../l10n/tr.dart';

class Reminder {
  const Reminder({
    required this.id,
    required this.hour,
    required this.minute,
    required this.title,
    required this.body,
    this.weekday,
  });

  final int id;
  final int hour;
  final int minute;
  final String title;
  final String body;

  /// День недели (1 = понедельник … 7 = воскресенье) для еженедельных
  /// напоминаний; null — каждый день.
  final int? weekday;
}

const morningReminderId = 1;
const eveningReminderId = 2;
const peakReminderId = 3;
const weeklyReminderId = 4;

/// Строит набор ежедневных напоминаний: утро, вечер и предупреждение
/// за 10 минут до часа, когда чаще всего тянет курить (по дневнику).
/// Если на главный триггер есть план «если — то», напоминание называет его.
///
/// В режиме закрепления ([maintenance], 90+ дней без срывов) убираем
/// ежедневные утро и вечер: остаются предупреждение и итоги недели.
List<Reminder> planReminders(
  Profile p,
  DiaryInsights insights, {
  bool maintenance = false,
  List<CopingPlan> plans = const [],
}) {
  final why = p.motivationText.isNotEmpty
      ? p.motivationText
      : p.motivations.isNotEmpty
      ? p.motivations.map((m) => m.label.toLowerCase()).join(', ')
      : null;

  final reminders = <Reminder>[
    if (!maintenance) ...[
      Reminder(
        id: morningReminderId,
        hour: 9,
        minute: 0,
        title: tr.remMorningTitle,
        body: why == null ? tr.remMorningBody : tr.remMorningWhy(why),
      ),
      Reminder(
        id: eveningReminderId,
        hour: 21,
        minute: 0,
        title: tr.remEveningTitle,
        body: tr.remEveningBody,
      ),
    ],
  ];

  final peak = insights.peakHour;
  if (peak != null) {
    final total = peak * 60 - 10;
    final minutes = total < 0 ? total + 24 * 60 : total;
    reminders.add(
      Reminder(
        id: peakReminderId,
        hour: minutes ~/ 60,
        minute: minutes % 60,
        title: tr.riskTitle,
        body: riskBody(
          insights,
          plan: planFor(plans, insights.topTrigger)?.actionInline,
        ),
      ),
    );
  }
  reminders.add(
    Reminder(
      id: weeklyReminderId,
      hour: 19,
      minute: 0,
      weekday: DateTime.sunday,
      title: tr.remWeeklyTitle,
      body: tr.remWeeklyBody,
    ),
  );
  return reminders;
}
