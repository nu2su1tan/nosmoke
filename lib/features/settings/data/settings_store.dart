import 'package:shared_preferences/shared_preferences.dart';

import '../domain/friend.dart';

class SettingsStore {
  static const _notifKey = 'notifications_enabled_v1';
  static const _friendNameKey = 'friend_name_v1';
  static const _friendPhoneKey = 'friend_phone_v1';
  static const _limitKey = 'daily_limit_v1';

  Future<bool> loadNotificationsEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_notifKey) ?? false;
  }

  Future<void> saveNotificationsEnabled(bool v) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_notifKey, v);
  }

  Future<Friend?> loadFriend() async {
    final prefs = await SharedPreferences.getInstance();
    final phone = prefs.getString(_friendPhoneKey);
    if (phone == null || phone.isEmpty) return null;
    return Friend(name: prefs.getString(_friendNameKey) ?? '', phone: phone);
  }

  Future<void> saveFriend(Friend? f) async {
    final prefs = await SharedPreferences.getInstance();
    if (f == null) {
      await prefs.remove(_friendNameKey);
      await prefs.remove(_friendPhoneKey);
    } else {
      await prefs.setString(_friendNameKey, f.name);
      await prefs.setString(_friendPhoneKey, f.phone);
    }
  }

  /// Свой дневной лимит сигарет; null — использовать план.
  Future<int?> loadDailyLimit() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_limitKey);
  }

  Future<void> saveDailyLimit(int? v) async {
    final prefs = await SharedPreferences.getInstance();
    if (v == null) {
      await prefs.remove(_limitKey);
    } else {
      await prefs.setInt(_limitKey, v);
    }
  }

  /// Удаляет все настройки (при сбросе приложения).
  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_notifKey);
    await prefs.remove(_limitKey);
    await prefs.remove('achievements_seen_v1');
    await prefs.remove(_friendNameKey);
    await prefs.remove(_friendPhoneKey);
    await prefs.remove('coach_ai_v1'); // осталось от старых версий
  }
}
