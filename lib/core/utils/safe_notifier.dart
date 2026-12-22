import 'package:flutter/foundation.dart';

/// Делает `notifyListeners()` безопасным после `dispose()`.
///
/// Контроллеры вызывают `await` на сеть и диск. Пока ответ идёт, контроллер
/// могут уничтожить (смена профиля, сброс данных), и тогда обычный
/// `notifyListeners()` бросит исключение. Здесь мы просто молча ничего
/// не делаем, если контроллер уже закрыт.
mixin SafeNotifier on ChangeNotifier {
  bool _disposed = false;

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
