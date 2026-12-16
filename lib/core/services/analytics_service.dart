import 'dart:async';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../app/features.dart';
import '../../firebase_options.dart';

/// Анонимные события для воронки: где люди бросают онбординг, пользуются ли
/// SOS, делятся ли прогрессом. Без личных данных: только название события и
/// несколько технических параметров (номер шага, результат SOS).
abstract class AnalyticsService {
  void log(String event, [Map<String, Object> params = const {}]);

  /// Есть ли настоящий сборщик статистики. Только тогда в настройках
  /// показывается переключатель согласия.
  bool get available => false;

  /// Согласился ли пользователь делиться анонимной статистикой.
  bool get enabled => false;

  Future<void> setEnabled(bool value) async {}
}

/// Ничего не отправляет (по умолчанию и в тестах).
class NoAnalytics implements AnalyticsService {
  const NoAnalytics();

  @override
  void log(String event, [Map<String, Object> params = const {}]) {
    if (kDebugMode) debugPrint('analytics: $event $params');
  }

  @override
  bool get available => false;

  @override
  bool get enabled => false;

  @override
  Future<void> setEnabled(bool value) async {}
}

/// Имена событий в одном месте, чтобы воронка не расходилась с кодом.
abstract class Ev {
  static const onboardingStep = 'onboarding_step';
  static const onboardingDone = 'onboarding_done';
  static const helperOpened = 'helper_opened';
  static const helperShared = 'helper_shared';
  static const sosOpened = 'sos_opened';
  static const sosResult = 'sos_result';
  static const shareCard = 'share_card';
  static const appError = 'app_error';
}

/// Страны, где аналитика по умолчанию выключена, пока человек не согласится
/// (ЕС, ЕЭЗ, Великобритания, Швейцария).
const _consentFirstCountries = {
  'AT', 'BE', 'BG', 'HR', 'CY', 'CZ', 'DK', 'EE', 'FI', 'FR', 'DE', 'GR', //
  'HU', 'IE', 'IT', 'LV', 'LT', 'LU', 'MT', 'NL', 'PL', 'PT', 'RO', 'SK',
  'SI', 'ES', 'SE', 'IS', 'LI', 'NO', 'GB', 'CH',
};

bool defaultAnalyticsConsent(String? countryCode) =>
    !_consentFirstCountries.contains(countryCode?.toUpperCase());

/// Отправляет события в Firebase, но только с согласия пользователя.
/// Выбор хранится отдельно от профиля и не стирается при «Начать заново».
class ConsentAnalytics implements AnalyticsService {
  // ignore: prefer_initializing_formals
  ConsentAnalytics(this._inner, {required bool enabled}) : _enabled = enabled;

  static const prefsKey = 'analytics_enabled_v1';

  final AnalyticsService _inner;
  bool _enabled;

  static Future<ConsentAnalytics> load(
    AnalyticsService inner, {
    String? countryCode,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final enabled =
        prefs.getBool(prefsKey) ?? defaultAnalyticsConsent(countryCode);
    await inner.setEnabled(enabled);
    return ConsentAnalytics(inner, enabled: enabled);
  }

  @override
  bool get available => true;

  @override
  bool get enabled => _enabled;

  @override
  void log(String event, [Map<String, Object> params = const {}]) {
    if (_enabled) _inner.log(event, params);
  }

  @override
  Future<void> setEnabled(bool value) async {
    _enabled = value;
    await _inner.setEnabled(value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(prefsKey, value);
  }
}

class FirebaseAnalyticsService implements AnalyticsService {
  FirebaseAnalyticsService._(this._fa);

  final FirebaseAnalytics _fa;

  /// null, если Firebase не включён флагом или не настроен: приложение
  /// продолжает работать без статистики.
  static Future<FirebaseAnalyticsService?> tryCreate() async {
    if (!firebaseEnabled) return null;
    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      return FirebaseAnalyticsService._(FirebaseAnalytics.instance);
    } catch (e) {
      debugPrint('Firebase unavailable, analytics off: $e');
      return null;
    }
  }

  @override
  void log(String event, [Map<String, Object> params = const {}]) {
    // Firebase принимает только строки и числа.
    final p = {
      for (final e in params.entries)
        e.key: e.value is bool ? ((e.value as bool) ? 1 : 0) : e.value,
    };
    unawaited(
      _fa.logEvent(name: event, parameters: p).catchError((Object e) {
        debugPrint('analytics failed: $e');
      }),
    );
  }

  @override
  bool get available => true;

  @override
  bool get enabled => true;

  @override
  Future<void> setEnabled(bool value) =>
      _fa.setAnalyticsCollectionEnabled(value);
}

/// Собирает аналитику для запуска приложения.
Future<AnalyticsService> createAnalytics({String? countryCode}) async {
  final firebase = await FirebaseAnalyticsService.tryCreate();
  if (firebase == null) return const NoAnalytics();
  return ConsentAnalytics.load(firebase, countryCode: countryCode);
}
