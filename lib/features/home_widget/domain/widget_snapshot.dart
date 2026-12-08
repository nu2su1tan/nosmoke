import '../../../core/utils/plural.dart';
import '../../profile/domain/profile.dart';
import '../../progress/domain/progress.dart';
import '../../../l10n/tr.dart';

/// Данные, которые показывает виджет на главном экране.
class WidgetSnapshot {
  const WidgetSnapshot({
    required this.title,
    required this.value,
    required this.unit,
    required this.subtitle,
  });

  final String title;
  final String value;
  final String unit;
  final String subtitle;

  Map<String, String> toMap() => {
    'title': title,
    'value': value,
    'unit': unit,
    'subtitle': subtitle,
    'sos': tr.wgSos,
  };

  @override
  bool operator ==(Object other) =>
      other is WidgetSnapshot &&
      other.title == title &&
      other.value == value &&
      other.unit == unit &&
      other.subtitle == subtitle;

  @override
  int get hashCode => Object.hash(title, value, unit, subtitle);
}

WidgetSnapshot buildWidgetSnapshot(
  Profile p,
  ProgressSnapshot s,
  DateTime now,
) {
  if (!s.started) {
    return WidgetSnapshot(
      title: 'NoSmoke',
      value: '—',
      unit: '',
      subtitle: tr.wgSoon,
    );
  }
  if (s.streakActive) {
    final d = s.cleanDays;
    return WidgetSnapshot(
      title: tr.progSmokeFree,
      value: '$d',
      unit: daysWord(d),
      subtitle: tr.wgSaved(p.money(s.moneySaved)),
    );
  }
  final limit = p.dailyLimit(now);
  return WidgetSnapshot(
    title: tr.progLimitToday,
    value: '$limit',
    unit: tr.cigsUnit(limit),
    subtitle: tr.wgDays(s.daysInProgram),
  );
}
