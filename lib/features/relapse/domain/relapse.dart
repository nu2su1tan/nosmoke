import '../../profile/domain/profile.dart';

class Relapse {
  const Relapse({
    required this.at,
    this.count = 1,
    this.note = '',
    this.trigger,
  });

  final DateTime at;
  final int count;
  final String note;

  /// Что спровоцировало срыв (тот же список, что в дневнике и SOS).
  final Trigger? trigger;

  Map<String, dynamic> toJson() => {
    'at': at.toIso8601String(),
    'count': count,
    'note': note,
    if (trigger != null) 'trigger': trigger!.name,
  };

  factory Relapse.fromJson(Map<String, dynamic> j) => Relapse(
    at: DateTime.parse(j['at'] as String),
    count: j['count'] as int,
    note: j['note'] as String? ?? '',
    trigger: Trigger.values.asNameMap()[j['trigger']],
  );
}
