import '../../../l10n/tr.dart';

enum BreathPhase { inhale, holdFull, exhale, holdEmpty }

/// Техника дыхания в SOS: фазы и их длительность в секундах.
enum BreathingTechnique {
  /// Вдох 4 с, выдох 6 с: длинный выдох успокаивает. Бесплатно.
  calm([(BreathPhase.inhale, 4), (BreathPhase.exhale, 6)]),

  /// «Квадрат»: вдох, задержка, выдох, задержка по 4 с.
  box([
    (BreathPhase.inhale, 4),
    (BreathPhase.holdFull, 4),
    (BreathPhase.exhale, 4),
    (BreathPhase.holdEmpty, 4),
  ]),

  /// 4-7-8: вдох 4 с, задержка 7 с, выдох 8 с.
  relax478([
    (BreathPhase.inhale, 4),
    (BreathPhase.holdFull, 7),
    (BreathPhase.exhale, 8),
  ]);

  const BreathingTechnique(this.phases);

  final List<(BreathPhase, int)> phases;

  /// Длина одного цикла, секунды.
  int get cycle => phases.fold(0, (a, p) => a + p.$2);

  bool get free => this == calm;

  String get title => switch (this) {
    calm => tr.brCalm,
    box => tr.brBox,
    relax478 => tr.brRelax,
  };

  String get pattern => phases.map((p) => p.$2).join('-');

  /// Фаза и доля её прохождения (0..1) для положения [t] в цикле (0..1).
  (BreathPhase, double) at(double t) {
    var s = (t.clamp(0.0, 1.0)) * cycle;
    for (final (phase, len) in phases) {
      if (s < len) return (phase, s / len);
      s -= len;
    }
    return (phases.last.$1, 1);
  }

  /// Размер круга 0..1: растёт на вдохе, держится на задержке, сжимается
  /// на выдохе.
  double scaleAt(double t) {
    final (phase, p) = at(t);
    return switch (phase) {
      BreathPhase.inhale => p,
      BreathPhase.holdFull => 1,
      BreathPhase.exhale => 1 - p,
      BreathPhase.holdEmpty => 0,
    };
  }
}

String breathLabel(BreathPhase p) => switch (p) {
  BreathPhase.inhale => tr.sosInhale,
  BreathPhase.exhale => tr.sosExhale,
  BreathPhase.holdFull || BreathPhase.holdEmpty => tr.brHold,
};
