import 'package:flutter/foundation.dart';

import '../../../core/storage/json_list_store.dart';
import '../../profile/domain/profile.dart';
import '../domain/coping_plan.dart';

/// Планы «если — то», не больше одного на триггер. Порядок — как в [Trigger].
class PlansController extends ChangeNotifier {
  PlansController(this._store);

  final JsonListStore<CopingPlan> _store;
  List<CopingPlan> _plans = const [];

  List<CopingPlan> get plans => _plans;

  CopingPlan? forTrigger(Trigger? t) => planFor(_plans, t);

  Future<void> load() async {
    _plans = _sorted(await _store.load());
    notifyListeners();
  }

  /// Сохраняет план для триггера; пустое действие удаляет план.
  Future<void> set(Trigger trigger, String action) async {
    final a = action.trim();
    _plans = _sorted([
      for (final p in _plans)
        if (p.trigger != trigger) p,
      if (a.isNotEmpty) CopingPlan(trigger: trigger, action: a),
    ]);
    notifyListeners();
    await _store.save(_plans);
  }

  Future<void> remove(Trigger trigger) => set(trigger, '');

  Future<void> clear() async {
    _plans = const [];
    notifyListeners();
    await _store.clear();
  }

  static List<CopingPlan> _sorted(List<CopingPlan> ps) =>
      [...ps]..sort((a, b) => a.trigger.index.compareTo(b.trigger.index));
}
