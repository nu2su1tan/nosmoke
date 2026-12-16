import 'package:flutter/foundation.dart';

import 'analytics_service.dart';

/// Отправляет необработанные ошибки событием `app_error` в ту же аналитику
/// (а значит, только с согласия пользователя). Текст ошибки не шлём: в нём
/// может оказаться что-то из дневника. Только тип и место в коде.
class ErrorReporter {
  ErrorReporter(this._analytics);

  final AnalyticsService _analytics;
  int _sent = 0;

  // ошибка в build может стрелять на каждый кадр, не заваливаем статистику
  static const maxPerLaunch = 10;

  void report(Object error, StackTrace? stack) {
    if (_sent >= maxPerLaunch) return;
    _sent++;
    var type = error.runtimeType.toString();
    if (type.length > 100) type = type.substring(0, 100);
    _analytics.log(Ev.appError, {'type': type, 'at': topFrame(stack)});
  }

  /// Первая строчка стека из нашего кода, иначе просто первая.
  static String topFrame(StackTrace? stack) {
    final lines = (stack?.toString() ?? '')
        .split('\n')
        .where((l) => l.trim().isNotEmpty);
    if (lines.isEmpty) return 'unknown';
    var line = lines.firstWhere(
      (l) => l.contains('package:nosmoke/'),
      orElse: () => lines.first,
    );
    line = line.replaceFirst(RegExp(r'^#\d+\s+'), '').trim();
    return line.length > 100 ? line.substring(0, 100) : line;
  }

  void install() {
    final prev = FlutterError.onError;
    FlutterError.onError = (details) {
      prev?.call(details);
      if (!details.silent) report(details.exception, details.stack);
    };
    final dispatcher = PlatformDispatcher.instance;
    final prevAsync = dispatcher.onError;
    dispatcher.onError = (error, stack) {
      report(error, stack);
      return prevAsync?.call(error, stack) ?? false;
    };
  }
}
