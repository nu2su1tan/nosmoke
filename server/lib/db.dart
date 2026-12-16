import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'models.dart';
import 'storage/json_storage.dart';
import 'storage/sqlite_storage.dart';
import 'storage/storage.dart';

export 'models.dart';
export 'storage/storage.dart' show CorruptDataError;

/// Всё состояние сервера. Читаем из памяти, а на диск пишет [Storage]:
/// JSON-файл или SQLite, смотря на расширение пути.
///
/// После изменения записи вызывай соответствующий put/delete, потом [save].
class Db {
  // ignore: prefer_initializing_formals
  Db({Storage? storage}) : _storage = storage;

  final Storage? _storage;

  final Map<String, User> users = {};
  final Map<String, Post> posts = {};
  final Map<String, List<Comment>> comments = {};
  final Map<String, Invite> invites = {};
  final Map<String, Link> links = {};
  final Map<String, Progress> progress = {};
  final Map<String, Message> messages = {};

  // токен -> id, чтобы не перебирать всех юзеров на каждый запрос
  final Map<String, String> _tokens = {};

  // что поменялось с прошлого save(); null = строку удалили
  final Map<(String, String), Object?> _changed = {};

  /// Журнал действий для ограничения частоты: ключ -> метки времени (мс).
  final Map<String, List<int>> actions = {};
  int _checks = 0;

  /// Открывает базу. `.db` — SQLite, всё остальное — JSON-файл, null — только память.
  ///
  /// Если файл есть, но не читается, бросает [CorruptDataError].
  static Db load(String? path) {
    if (path == null) return Db();
    if (!path.endsWith('.db')) return Db(storage: JsonStorage(path)).._read();

    final fresh = !File(path).existsSync();
    final old = '${path.substring(0, path.length - 3)}.json';
    // старые данные читаем ДО создания .db: если json битый, не хотим
    // оставить после себя пустую базу, с которой сервер потом бодро стартанёт
    Map<String, Map<String, Object?>>? imported;
    if (fresh && File(old).existsSync()) imported = JsonStorage(old).read();

    final db = Db(storage: SqliteStorage(path)).._read();
    if (imported != null) {
      db._fill(imported);
      for (final t in db._snapshot().entries) {
        for (final row in t.value.entries) {
          db._changed[(t.key, row.key)] = row.value;
        }
      }
      db.save();
    }
    return db;
  }

  void _read() {
    _fill(_storage!.read());
  }

  void _fill(Map<String, Map<String, Object?>> data) {
    Map<String, T> table<T>(String name, T Function(Map) parse) => {
      for (final e in (data[name] ?? {}).entries) e.key: parse(e.value as Map),
    };
    try {
      users.addAll(table('users', User.fromJson));
      posts.addAll(table('posts', Post.fromJson));
      invites.addAll(table('invites', Invite.fromJson));
      links.addAll(table('links', Link.fromJson));
      progress.addAll(table('progress', Progress.fromJson));
      messages.addAll(table('messages', Message.fromJson));
      for (final e in (data['comments'] ?? {}).entries) {
        comments[e.key] = [
          for (final c in e.value as List) Comment.fromJson(c as Map),
        ];
      }
    } catch (e) {
      _storage?.close();
      throw CorruptDataError('данные', e);
    }
    for (final u in users.values) {
      _tokens[u.token] = u.id;
    }
  }

  User? userByToken(String token) => users[_tokens[token]];

  void putUser(User u) {
    users[u.id] = u;
    _tokens[u.token] = u.id;
    _changed[('users', u.id)] = u.toJson();
  }

  void deleteUser(String id) {
    final u = users.remove(id);
    if (u != null) _tokens.remove(u.token);
    _changed[('users', id)] = null;
  }

  void putPost(Post p) {
    posts[p.id] = p;
    _changed[('posts', p.id)] = p.toJson();
  }

  void deletePost(String id) {
    posts.remove(id);
    _changed[('posts', id)] = null;
    deleteComments(id);
  }

  void putComments(String postId, List<Comment> list) {
    comments[postId] = list;
    _changed[('comments', postId)] = [for (final c in list) c.toJson()];
  }

  void deleteComments(String postId) {
    comments.remove(postId);
    _changed[('comments', postId)] = null;
  }

  void putInvite(String code, Invite i) {
    invites[code] = i;
    _changed[('invites', code)] = i.toJson();
  }

  void deleteInvite(String code) {
    invites.remove(code);
    _changed[('invites', code)] = null;
  }

  void putLink(Link l) {
    links[l.key] = l;
    _changed[('links', l.key)] = l.toJson();
  }

  void deleteLink(String key) {
    links.remove(key);
    _changed[('links', key)] = null;
  }

  void putProgress(String userId, Progress p) {
    progress[userId] = p;
    _changed[('progress', userId)] = p.toJson();
  }

  void deleteProgress(String userId) {
    progress.remove(userId);
    _changed[('progress', userId)] = null;
  }

  void putMessage(Message m) {
    messages[m.id] = m;
    _changed[('messages', m.id)] = m.toJson();
  }

  void deleteMessage(String id) {
    messages.remove(id);
    _changed[('messages', id)] = null;
  }

  Map<String, Map<String, Object?>> _snapshot() {
    Map<String, Object?> dump<T>(Map<String, T> m, Object? Function(T) f) => {
      for (final e in m.entries) e.key: f(e.value),
    };
    return {
      'users': dump(users, (u) => u.toJson()),
      'posts': dump(posts, (p) => p.toJson()),
      'comments': dump(comments, (l) => [for (final c in l) c.toJson()]),
      'invites': dump(invites, (i) => i.toJson()),
      'links': dump(links, (l) => l.toJson()),
      'progress': dump(progress, (p) => p.toJson()),
      'messages': dump(messages, (m) => m.toJson()),
    };
  }

  void save() {
    _storage?.write(_snapshot, _changed);
    _changed.clear();
  }

  void close() => _storage?.close();

  /// true, если действие [key] за последний [window] выполнено меньше [limit]
  /// раз; при этом записывает его.
  bool allow(String key, int limit, Duration window, DateTime now) {
    // Ключей по одному на пользователя и действие: время от времени убираем
    // те, где не было действий больше суток, чтобы журнал не рос вечно.
    if (++_checks % 1000 == 0) {
      final stale = now
          .subtract(const Duration(days: 2))
          .millisecondsSinceEpoch;
      actions.removeWhere((_, l) => l.isEmpty || l.last < stale);
    }
    final cutoff = now.subtract(window).millisecondsSinceEpoch;
    final list = actions.putIfAbsent(key, () => []);
    list.removeWhere((t) => t < cutoff);
    if (list.length >= limit) return false;
    list.add(now.millisecondsSinceEpoch);
    return true;
  }
}

const _adjectives = [
  'Тихий',
  'Смелый',
  'Ясный',
  'Добрый',
  'Стойкий',
  'Лёгкий',
  'Бодрый',
  'Мудрый',
];
const _nouns = [
  'кедр',
  'ветер',
  'ручей',
  'маяк',
  'сокол',
  'рассвет',
  'камень',
  'парус',
];

String randomNick(Random r) =>
    '${_adjectives[r.nextInt(_adjectives.length)]} '
    '${_nouns[r.nextInt(_nouns.length)]} ${100 + r.nextInt(900)}';

String randomToken(Random r, [int bytes = 24]) => base64UrlEncode(
  List<int>.generate(bytes, (_) => r.nextInt(256)),
).replaceAll('=', '');

String randomId(Random r) => randomToken(r, 9);

/// Код приглашения без похожих символов (0/O, 1/I).
String randomInviteCode(Random r) {
  const alphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
  return List.generate(6, (_) => alphabet[r.nextInt(alphabet.length)]).join();
}
