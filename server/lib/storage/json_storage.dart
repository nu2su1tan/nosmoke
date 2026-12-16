import 'dart:convert';
import 'dart:io';

import 'storage.dart';

class JsonStorage extends Storage {
  JsonStorage(this.path);

  final String path;

  @override
  Map<String, Map<String, Object?>> read() {
    final file = File(path);
    if (!file.existsSync()) return {};
    try {
      final j = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
      Map<String, Object?> map(String k) =>
          Map<String, Object?>.from(j[k] as Map? ?? {});
      List list(String k) => j[k] as List? ?? [];
      // links и messages исторически лежат списками, тут даём им ключи
      return {
        'users': map('users'),
        'posts': {for (final p in list('posts')) (p as Map)['id'] as String: p},
        'comments': map('comments'),
        'invites': map('invites'),
        'links': {
          for (final l in list('links'))
            '${(l as Map)['ownerId']}|${l['supporterId']}': l,
        },
        'progress': map('progress'),
        'messages': {
          for (final m in list('messages')) (m as Map)['id'] as String: m,
        },
      };
    } catch (e) {
      throw CorruptDataError(path, e);
    }
  }

  @override
  void write(
    Map<String, Map<String, Object?>> Function() all,
    Map<(String, String), Object?> changed,
  ) {
    final data = all();
    final tmp = File('$path.tmp');
    tmp.writeAsStringSync(
      jsonEncode({
        ...data,
        // наружу обратно списками, чтобы формат файла не менялся
        'posts': data['posts']!.values.toList(),
        'links': data['links']!.values.toList(),
        'messages': data['messages']!.values.toList(),
      }),
      flush: true,
    );
    tmp.renameSync(path); // атомарная замена, чтобы файл не остался половинным
  }
}
