import 'package:shared_preferences/shared_preferences.dart';

/// Какие достижения пользователь уже видел (чтобы не показывать повторно).
class AchievementsStore {
  static const key = 'achievements_seen_v1';

  /// null — ещё ни разу не сохраняли (первый запуск).
  Future<Set<String>?> load() async {
    final prefs = await SharedPreferences.getInstance();
    final l = prefs.getStringList(key);
    return l?.toSet();
  }

  Future<void> save(Set<String> ids) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(key, ids.toList()..sort());
  }
}
