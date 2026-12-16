import 'dart:convert';
import 'dart:ffi';
import 'dart:io';
import 'dart:typed_data';

import 'storage.dart';

// Минимальная обёртка над системным libsqlite3. Пакет sqlite3 тянет build hooks,
// а с ними не работает `dart compile exe`, которым мы собираем сервер в setup.sh.
// Нам нужно всего семь функций, так что дешевле позвать их напрямую.

typedef _P = Pointer<Void>;
typedef _S = Pointer<Uint8>;

final _libc = DynamicLibrary.process();
final _malloc = _libc.lookupFunction<_S Function(IntPtr), _S Function(int)>(
  'malloc',
);
final _free = _libc.lookupFunction<Void Function(_S), void Function(_S)>(
  'free',
);

DynamicLibrary _openLib() {
  final names = Platform.isMacOS
      ? ['/usr/lib/libsqlite3.dylib', 'libsqlite3.dylib']
      : ['libsqlite3.so.0', 'libsqlite3.so'];
  Object? last;
  for (final n in names) {
    try {
      return DynamicLibrary.open(n);
    } catch (e) {
      last = e;
    }
  }
  throw StateError('Не нашёл libsqlite3 (apt-get install libsqlite3-0): $last');
}

class _Api {
  _Api(DynamicLibrary l)
    : open = l
          .lookupFunction<
            Int32 Function(_S, Pointer<_P>),
            int Function(_S, Pointer<_P>)
          >('sqlite3_open'),
      close = l.lookupFunction<Int32 Function(_P), int Function(_P)>(
        'sqlite3_close',
      ),
      prepare = l
          .lookupFunction<
            Int32 Function(_P, _S, Int32, Pointer<_P>, _P),
            int Function(_P, _S, int, Pointer<_P>, _P)
          >('sqlite3_prepare_v2'),
      bindText = l
          .lookupFunction<
            Int32 Function(_P, Int32, _S, Int32, IntPtr),
            int Function(_P, int, _S, int, int)
          >('sqlite3_bind_text'),
      step = l.lookupFunction<Int32 Function(_P), int Function(_P)>(
        'sqlite3_step',
      ),
      columnText = l
          .lookupFunction<_S Function(_P, Int32), _S Function(_P, int)>(
            'sqlite3_column_text',
          ),
      columnBytes = l
          .lookupFunction<Int32 Function(_P, Int32), int Function(_P, int)>(
            'sqlite3_column_bytes',
          ),
      finalize = l.lookupFunction<Int32 Function(_P), int Function(_P)>(
        'sqlite3_finalize',
      );

  final int Function(_S, Pointer<_P>) open;
  final int Function(_P) close;
  final int Function(_P, _S, int, Pointer<_P>, _P) prepare;
  final int Function(_P, int, _S, int, int) bindText;
  final int Function(_P) step;
  final _S Function(_P, int) columnText;
  final int Function(_P, int) columnBytes;
  final int Function(_P) finalize;
}

const _row = 100, _done = 101;
const _transient = -1; // SQLITE_TRANSIENT: sqlite сам скопирует строку

_S _cstr(String s) {
  final bytes = utf8.encode(s);
  final p = _malloc(bytes.length + 1);
  p.asTypedList(bytes.length + 1)
    ..setAll(0, bytes)
    ..[bytes.length] = 0;
  return p;
}

class SqliteStorage extends Storage {
  SqliteStorage(this.path) {
    final name = _cstr(path);
    final out = _malloc(sizeOf<_P>()).cast<_P>();
    final rc = _api.open(name, out);
    _db = out.value;
    _free(out.cast());
    _free(name);
    if (rc != 0) throw CorruptDataError(path, 'sqlite3_open: $rc');
    try {
      _run('PRAGMA journal_mode=WAL');
      _run(
        'CREATE TABLE IF NOT EXISTS docs ('
        'tbl TEXT NOT NULL, id TEXT NOT NULL, body TEXT NOT NULL, '
        'PRIMARY KEY (tbl, id))',
      );
    } catch (e) {
      close();
      throw CorruptDataError(path, e);
    }
  }

  final String path;
  final _api = _Api(_openLib());
  late _P _db;
  bool _closed = false;

  List<List<String>> _run(
    String sql, [
    List<String> args = const [],
    int columns = 0,
  ]) {
    final text = _cstr(sql);
    final out = _malloc(sizeOf<_P>()).cast<_P>();
    var rc = _api.prepare(_db, text, -1, out, nullptr);
    final st = out.value;
    _free(out.cast());
    _free(text);
    if (rc != 0) throw StateError('sqlite prepare $rc: $sql');
    try {
      for (var i = 0; i < args.length; i++) {
        final v = _cstr(args[i]);
        rc = _api.bindText(st, i + 1, v, -1, _transient);
        _free(v);
        if (rc != 0) throw StateError('sqlite bind $rc: $sql');
      }
      final rows = <List<String>>[];
      while ((rc = _api.step(st)) == _row) {
        rows.add([
          for (var c = 0; c < columns; c++)
            () {
              final p = _api.columnText(st, c);
              final n = _api.columnBytes(st, c);
              return utf8.decode(Uint8List.fromList(p.asTypedList(n)));
            }(),
        ]);
      }
      if (rc != _done) throw StateError('sqlite step $rc: $sql');
      return rows;
    } finally {
      _api.finalize(st);
    }
  }

  @override
  Map<String, Map<String, Object?>> read() {
    final out = <String, Map<String, Object?>>{};
    try {
      for (final r in _run(
        'SELECT tbl, id, body FROM docs ORDER BY rowid',
        [],
        3,
      )) {
        (out[r[0]] ??= {})[r[1]] = jsonDecode(r[2]);
      }
    } catch (e) {
      throw CorruptDataError(path, e);
    }
    return out;
  }

  @override
  void write(
    Map<String, Map<String, Object?>> Function() all,
    Map<(String, String), Object?> changed,
  ) {
    if (changed.isEmpty) return;
    _run('BEGIN IMMEDIATE');
    try {
      for (final e in changed.entries) {
        final (tbl, id) = e.key;
        if (e.value == null) {
          _run('DELETE FROM docs WHERE tbl = ? AND id = ?', [tbl, id]);
        } else {
          _run(
            'INSERT INTO docs (tbl, id, body) VALUES (?, ?, ?) '
            'ON CONFLICT (tbl, id) DO UPDATE SET body = excluded.body',
            [tbl, id, jsonEncode(e.value)],
          );
        }
      }
      _run('COMMIT');
    } catch (_) {
      _run('ROLLBACK');
      rethrow;
    }
  }

  @override
  void close() {
    if (_closed) return;
    _closed = true;
    _api.close(_db);
  }
}
