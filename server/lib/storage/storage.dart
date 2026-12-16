/// Куда база сохраняется между перезапусками.
///
/// Данные ходят в виде «таблица -> id -> json». JSON-файлу всё равно, что
/// изменилось (он пишется целиком), а SQLite пишет только строки из [changed].
abstract class Storage {
  Map<String, Map<String, Object?>> read();

  void write(
    Map<String, Map<String, Object?>> Function() all,
    Map<(String, String), Object?> changed,
  );

  void close() {}
}

/// Файл с данными есть, но прочитать его нельзя. Сервер с такой базой
/// стартовать не должен: первое же сохранение затрёт всё.
class CorruptDataError implements Exception {
  CorruptDataError(this.path, this.cause);

  final String path;
  final Object cause;

  @override
  String toString() =>
      'Не удалось прочитать базу $path ($cause). Сервер остановлен, файл не '
      'тронут: восстановите его из бэкапа или уберите в сторону вручную.';
}
