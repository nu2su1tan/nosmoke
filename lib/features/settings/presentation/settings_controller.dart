import 'package:flutter/foundation.dart';

import '../../notifications/data/notification_service.dart';
import '../data/settings_store.dart';
import '../domain/friend.dart';
import '../../../core/utils/safe_notifier.dart';

class SettingsController extends ChangeNotifier with SafeNotifier {
  SettingsController(this._store, this._notifications);

  final SettingsStore _store;
  final NotificationService _notifications;
  bool _notificationsEnabled = false;
  Friend? _friend;
  int? _dailyLimit;

  bool get notificationsEnabled => _notificationsEnabled;

  /// Свой дневной лимит сигарет; null — лимит берётся из плана.
  int? get dailyLimit => _dailyLimit;

  /// Контакт, которому звоним из экрана SOS.
  Friend? get friend => _friend;

  Future<void> load() async {
    _notificationsEnabled = await _store.loadNotificationsEnabled();
    _friend = await _store.loadFriend();
    _dailyLimit = await _store.loadDailyLimit();
    notifyListeners();
  }

  Future<void> setFriend(Friend? f) async {
    _friend = f;
    notifyListeners();
    await _store.saveFriend(f);
  }

  Future<void> setDailyLimit(int? v) async {
    _dailyLimit = v;
    notifyListeners();
    await _store.saveDailyLimit(v);
  }

  Future<void> clear() async {
    _notificationsEnabled = false;
    _dailyLimit = null;
    _friend = null;
    notifyListeners();
    await _store.clear();
  }

  /// Включает/выключает напоминания. При включении просит разрешение;
  /// возвращает false, если пользователь отказал.
  Future<bool> setNotificationsEnabled(bool value) async {
    if (value) {
      final granted = await _notifications.requestPermission();
      if (!granted) {
        _notificationsEnabled = false;
        await _store.saveNotificationsEnabled(false);
        notifyListeners();
        return false;
      }
    } else {
      await _notifications.cancelAll();
    }
    _notificationsEnabled = value;
    await _store.saveNotificationsEnabled(value);
    notifyListeners();
    return true;
  }
}
