import '../../diary/domain/craving_entry.dart';
import '../../profile/domain/profile.dart';

/// План «если — то»: что человек сделает, когда сработает триггер.
/// [action] — либо готовое действие из [copingActions] (хранится по-русски,
/// как в дневнике), либо свои слова.
class CopingPlan {
  const CopingPlan({required this.trigger, required this.action});

  final Trigger trigger;
  final String action;

  /// Действие для показа на текущем языке.
  String get actionLabel => copingLabel(action);

  /// Действие внутри фразы («Твой план: выйду на балкон»): строчная только
  /// первая буква, чтобы не испортить имена в своих словах.
  String get actionInline {
    final a = actionLabel;
    return a.isEmpty ? a : a[0].toLowerCase() + a.substring(1);
  }

  Map<String, dynamic> toJson() => {'trigger': trigger.name, 'action': action};

  factory CopingPlan.fromJson(Map<String, dynamic> j) => CopingPlan(
    trigger: Trigger.values.byName(j['trigger'] as String),
    action: j['action'] as String,
  );
}

/// План для триггера или null.
CopingPlan? planFor(List<CopingPlan> plans, Trigger? trigger) {
  if (trigger == null) return null;
  for (final p in plans) {
    if (p.trigger == trigger) return p;
  }
  return null;
}
