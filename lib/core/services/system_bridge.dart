import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Связь с iOS вне экрана приложения: Live Activity SOS, запуск SOS из Siri
/// и Пункта управления, данные для Apple Watch. На других платформах
/// ничего не делает.
abstract class SystemBridge {
  /// Показать обратный отсчёт тяги на экране блокировки и в Dynamic Island.
  Future<void> sosStarted({
    required String title,
    required String reason,
    required Duration left,
  });

  Future<void> sosEnded();

  /// Просили ли открыть SOS из Siri, «Команд» или Пункта управления.
  /// Флаг сбрасывается при чтении.
  Future<bool> consumePendingSos();

  /// То же, что показывает виджет, — для часов.
  Future<void> updateWatch(Map<String, String> data);
}

class PlatformSystemBridge implements SystemBridge {
  const PlatformSystemBridge();

  static const _channel = MethodChannel('nosmoke/native');

  bool get _ios => !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;

  Future<T?> _call<T>(String method, [Object? args]) async {
    if (!_ios) return null;
    try {
      return await _channel.invokeMethod<T>(method, args);
    } on PlatformException catch (e) {
      debugPrint('Native $method failed: $e');
    } on MissingPluginException {
      // Старый билд без канала: не ошибка.
    }
    return null;
  }

  @override
  Future<void> sosStarted({
    required String title,
    required String reason,
    required Duration left,
  }) => _call<void>('sosStart', {
    'title': title,
    'reason': reason,
    'seconds': left.inSeconds,
  });

  @override
  Future<void> sosEnded() => _call<void>('sosEnd');

  @override
  Future<bool> consumePendingSos() async =>
      await _call<bool>('consumePendingSos') ?? false;

  @override
  Future<void> updateWatch(Map<String, String> data) =>
      _call<void>('updateWatch', data);
}
