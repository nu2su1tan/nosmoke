import 'package:flutter/foundation.dart';

import '../../../core/storage/json_list_store.dart';
import '../domain/savings_goal.dart';

/// Цели накопления. Порядок в списке — очередь, в которой копятся деньги.
class GoalController extends ChangeNotifier {
  GoalController(this._store);

  final JsonListStore<SavingsGoal> _store;
  List<SavingsGoal> _goals = const [];

  List<SavingsGoal> get goals => _goals;

  List<SavingsGoal> get active => _goals.where((g) => !g.bought).toList();

  /// Первая цель в очереди (её видно на главной).
  SavingsGoal? get goal {
    for (final g in _goals) {
      if (!g.bought) return g;
    }
    return null;
  }

  Future<void> load() async {
    _goals = await _store.load();
    notifyListeners();
  }

  Future<void> add(SavingsGoal g) => _save([..._goals, g]);

  Future<void> update(SavingsGoal g) =>
      _save([for (final x in _goals) x.sameAs(g) ? g : x]);

  Future<void> remove(SavingsGoal g) => _save([
    for (final x in _goals)
      if (!x.sameAs(g)) x,
  ]);

  Future<void> markBought(SavingsGoal g, DateTime at) =>
      update(g.copyWith(boughtAt: at));

  /// Поставить цель первой в очереди.
  Future<void> makeFirst(SavingsGoal g) => _save([
    g,
    for (final x in _goals)
      if (!x.sameAs(g)) x,
  ]);

  Future<void> clear() async {
    _goals = const [];
    notifyListeners();
    await _store.clear();
  }

  Future<void> _save(List<SavingsGoal> goals) async {
    _goals = goals;
    notifyListeners();
    await _store.save(goals);
  }
}
