class SavingsGoal {
  const SavingsGoal({
    required this.title,
    required this.target,
    required this.createdAt,
    this.boughtAt,
  });

  final String title;
  final double target;

  /// Время создания; заодно служит идентификатором цели.
  final DateTime createdAt;

  /// Когда человек отметил покупку; null — цель ещё копится.
  final DateTime? boughtAt;

  bool get bought => boughtAt != null;

  bool sameAs(SavingsGoal o) => o.createdAt == createdAt;

  SavingsGoal copyWith({String? title, double? target, DateTime? boughtAt}) =>
      SavingsGoal(
        title: title ?? this.title,
        target: target ?? this.target,
        createdAt: createdAt,
        boughtAt: boughtAt ?? this.boughtAt,
      );

  Map<String, dynamic> toJson() => {
    'title': title,
    'target': target,
    'createdAt': createdAt.toIso8601String(),
    if (boughtAt != null) 'boughtAt': boughtAt!.toIso8601String(),
  };

  factory SavingsGoal.fromJson(Map<String, dynamic> j) => SavingsGoal(
    title: j['title'] as String,
    target: (j['target'] as num).toDouble(),
    createdAt: DateTime.parse(j['createdAt'] as String),
    boughtAt: j['boughtAt'] == null
        ? null
        : DateTime.parse(j['boughtAt'] as String),
  );
}

class GoalStatus {
  const GoalStatus({
    required this.fraction,
    required this.remaining,
    required this.reached,
    required this.daysLeft,
    this.collected = 0,
  });

  /// Доля пути, 0..1.
  final double fraction;

  /// Сколько осталось накопить (не меньше нуля).
  final double remaining;
  final bool reached;

  /// Через сколько дней цель будет достигнута при текущей экономии
  /// (null — если экономии нет или цель уже достигнута).
  final int? daysLeft;

  /// Сколько денег уже приходится на эту цель.
  final double collected;
}

/// [saved] — накоплено с начала программы, [perDay] — экономия в день
/// (0, если сейчас человек ещё курит по плану и экономия нестабильна).
GoalStatus goalStatus(SavingsGoal goal, double saved, double perDay) {
  final target = goal.target <= 0 ? 1.0 : goal.target;
  return _status(goal, saved, (target - saved).clamp(0.0, target), perDay);
}

/// [neededAhead] — сколько ещё нужно накопить до этой цели включительно
/// (с учётом целей перед ней в очереди).
GoalStatus _status(
  SavingsGoal goal,
  double collected,
  double neededAhead,
  double perDay,
) {
  final target = goal.target <= 0 ? 1.0 : goal.target;
  final reached = collected >= target;
  final remaining = reached ? 0.0 : target - collected;
  return GoalStatus(
    fraction: (collected / target).clamp(0.0, 1.0),
    remaining: remaining,
    reached: reached,
    collected: collected.clamp(0.0, target),
    daysLeft: reached || perDay <= 0 ? null : (neededAhead / perDay).ceil(),
  );
}

/// Кошелёк: куда ушли сэкономленные деньги.
class Wallet {
  const Wallet({
    required this.active,
    required this.statuses,
    required this.bought,
    required this.spent,
    required this.free,
  });

  /// Цели, которые копятся, по очереди.
  final List<SavingsGoal> active;

  /// Статусы в том же порядке, что [active].
  final List<GoalStatus> statuses;

  /// Купленные цели, новые сверху.
  final List<SavingsGoal> bought;

  /// Потрачено на купленные цели.
  final double spent;

  /// Деньги, которые не легли ни на одну цель.
  final double free;
}

/// Распределяет [saved] по целям: сначала вычитаются купленные, остальное
/// наполняет цели по очереди. Прогноз в днях учитывает очередь: вторая цель
/// начнёт копиться, только когда наберётся первая.
Wallet buildWallet(List<SavingsGoal> goals, double saved, double perDay) {
  final bought = goals.where((g) => g.bought).toList()
    ..sort((a, b) => b.boughtAt!.compareTo(a.boughtAt!));
  final active = goals.where((g) => !g.bought).toList();
  final spent = bought.fold<double>(0, (a, g) => a + g.target);
  var available = (saved - spent).clamp(0.0, double.infinity);
  var queueRemaining = 0.0;
  final statuses = <GoalStatus>[];
  for (final g in active) {
    final target = g.target <= 0 ? 1.0 : g.target;
    final got = available < target ? available : target;
    available -= got;
    queueRemaining += target - got;
    statuses.add(_status(g, got, queueRemaining, perDay));
  }
  return Wallet(
    active: active,
    statuses: statuses,
    bought: bought,
    spent: spent,
    free: available,
  );
}
