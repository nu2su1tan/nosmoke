import '../../../l10n/tr.dart';

class HealthMilestone {
  HealthMilestone(this.after, this._title, this._description);

  final Duration after;
  final String Function() _title;
  final String Function() _description;

  String get title => _title();
  String get description => _description();
}

final healthMilestones = <HealthMilestone>[
  HealthMilestone(const Duration(minutes: 20), () => tr.hm1t, () => tr.hm1d),
  HealthMilestone(const Duration(hours: 8), () => tr.hm2t, () => tr.hm2d),
  HealthMilestone(const Duration(hours: 24), () => tr.hm3t, () => tr.hm3d),
  HealthMilestone(const Duration(hours: 48), () => tr.hm4t, () => tr.hm4d),
  HealthMilestone(const Duration(hours: 72), () => tr.hm5t, () => tr.hm5d),
  HealthMilestone(const Duration(days: 14), () => tr.hm6t, () => tr.hm6d),
  HealthMilestone(const Duration(days: 30), () => tr.hm7t, () => tr.hm7d),
  HealthMilestone(const Duration(days: 90), () => tr.hm8t, () => tr.hm8d),
  HealthMilestone(const Duration(days: 365), () => tr.hm9t, () => tr.hm9d),
];

/// Ближайшая ещё не достигнутая веха или null, если все пройдены.
HealthMilestone? nextMilestone(Duration smokeFree) {
  for (final m in healthMilestones) {
    if (smokeFree < m.after) return m;
  }
  return null;
}

/// Доля пути до ближайшей вехи, 0..1.
double milestoneProgress(Duration smokeFree) {
  final next = nextMilestone(smokeFree);
  if (next == null) return 1;
  final idx = healthMilestones.indexOf(next);
  final prev = idx == 0 ? Duration.zero : healthMilestones[idx - 1].after;
  final span = (next.after - prev).inSeconds;
  return ((smokeFree - prev).inSeconds / span).clamp(0.0, 1.0);
}
