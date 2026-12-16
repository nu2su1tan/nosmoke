import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Анонимная учётная запись на сервере сообщества.
class RemoteAccount {
  const RemoteAccount({
    required this.baseUrl,
    required this.userId,
    required this.token,
    required this.nick,
  });

  final String baseUrl;
  final String userId;
  final String token;
  final String nick;

  Map<String, dynamic> toJson() => {
    'baseUrl': baseUrl,
    'userId': userId,
    'token': token,
    'nick': nick,
  };

  factory RemoteAccount.fromJson(Map<String, dynamic> j) => RemoteAccount(
    baseUrl: j['baseUrl'] as String,
    userId: j['userId'] as String,
    token: j['token'] as String,
    nick: j['nick'] as String,
  );
}

class AccountStore {
  static const _key = 'account_v1';
  static const _pendingKey = 'account_pending_deletions_v1';

  Future<List<RemoteAccount>> pendingDeletions() async {
    final prefs = await SharedPreferences.getInstance();
    final out = <RemoteAccount>[];
    for (final raw in prefs.getStringList(_pendingKey) ?? <String>[]) {
      try {
        out.add(
          RemoteAccount.fromJson(jsonDecode(raw) as Map<String, dynamic>),
        );
      } catch (_) {}
    }
    return out;
  }

  Future<void> addPendingDeletion(RemoteAccount a) async {
    final list = await pendingDeletions();
    if (list.any((x) => x.token == a.token)) return;
    await _savePending([...list, a]);
  }

  Future<void> removePendingDeletion(String token) async {
    final list = await pendingDeletions();
    await _savePending(list.where((x) => x.token != token).toList());
  }

  Future<void> _savePending(List<RemoteAccount> list) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_pendingKey, [
      for (final a in list) jsonEncode(a.toJson()),
    ]);
  }

  Future<RemoteAccount?> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return null;
    try {
      return RemoteAccount.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> save(RemoteAccount a) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(a.toJson()));
  }

  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
