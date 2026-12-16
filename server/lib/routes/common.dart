import 'dart:convert';
import 'dart:math';

import 'package:shelf/shelf.dart';

import '../db.dart';

class HttpError implements Exception {
  HttpError(this.status, this.code);

  final int status;
  final String code;
}

Response jsonRes(Object body, [int status = 200]) => Response(
  status,
  body: jsonEncode(body),
  headers: {'content-type': 'application/json; charset=utf-8'},
);

/// То, что нужно всем группам роутов.
class Ctx {
  Ctx(this.db, this.clock, this.rnd);

  final Db db;
  final DateTime Function() clock;
  final Random rnd;

  User auth(Request req) {
    final token = req.headers['x-user-token'];
    final u = token == null ? null : db.userByToken(token);
    if (u == null) throw HttpError(401, 'unauthorized');
    return u;
  }

  Future<Map<String, dynamic>> body(Request req) async {
    try {
      final raw = await req.readAsString();
      if (raw.isEmpty) return {};
      final j = jsonDecode(raw);
      if (j is Map<String, dynamic>) return j;
    } catch (_) {}
    throw HttpError(400, 'bad_json');
  }

  void limit(
    String key,
    int n,
    Duration w, {
    int status = 429,
    String code = 'rate_limited',
  }) {
    if (!db.allow(key, n, w, clock())) throw HttpError(status, code);
  }

  String now() => clock().toUtc().toIso8601String();
}

/// Строковое поле запроса; число или объект вместо строки — как пустое.
String? str(Map<String, dynamic> j, String k) {
  final v = j[k];
  return v is String ? v : null;
}

/// Адрес клиента. Caddy дописывает настоящий адрес в конец
/// X-Forwarded-For, а начало заголовка может подделать сам клиент.
String clientIp(Request req) {
  final xff = req.headers['x-forwarded-for'];
  if (xff == null || xff.trim().isEmpty) return 'local';
  return xff.split(',').last.trim();
}
