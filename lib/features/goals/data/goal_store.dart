import '../../../core/storage/json_list_store.dart';
import '../domain/savings_goal.dart';

/// Цели накопления, в порядке очереди. Ключ прежний: раньше цель была одна,
/// и старые данные читаются как список из одной цели.
JsonListStore<SavingsGoal> goalStore() => JsonListStore<SavingsGoal>(
  key: 'goal_v1',
  fromJson: SavingsGoal.fromJson,
  toJson: (g) => g.toJson(),
);
