import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Отмеченные дни программы на 30 дней.
class ProgramController extends ChangeNotifier {
  static const _key = 'program_v1';

  Set<int> _done = const {};

  Set<int> get done => _done;

  Future<void> load() async {
    final raw = (await SharedPreferences.getInstance()).getStringList(_key);
    _done = {for (final s in raw ?? const <String>[]) ?int.tryParse(s)};
    notifyListeners();
  }

  Future<void> toggle(int day) async {
    _done = _done.contains(day) ? ({..._done}..remove(day)) : {..._done, day};
    notifyListeners();
    await (await SharedPreferences.getInstance()).setStringList(_key, [
      for (final d in _done) '$d',
    ]);
  }

  Future<void> clear() async {
    _done = const {};
    notifyListeners();
    await (await SharedPreferences.getInstance()).remove(_key);
  }
}
