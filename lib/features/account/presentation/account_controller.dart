import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../../core/network/api_client.dart';
import '../data/account_store.dart';

/// Адрес сервера по умолчанию (для продакшена):
/// flutter build ... --dart-define=SERVER_URL=https://api.example.com
const defaultServerUrl = String.fromEnvironment('SERVER_URL');

enum ConnectError { invalidUrl, network, server }

/// Подключение к серверу сообщества. Работает анонимно: сервер выдаёт
/// псевдоним и токен, никаких личных данных не нужно.
class AccountController extends ChangeNotifier {
  AccountController(
    this._store, {
    http.Client Function()? clientFactory,
    this.initialUrl = defaultServerUrl,
  }) : _clientFactory = clientFactory ?? http.Client.new;

  final AccountStore _store;
  final http.Client Function() _clientFactory;
  final String initialUrl;

  /// Один HTTP-клиент на всё время жизни: соединения переиспользуются.
  late final http.Client _http = _clientFactory();

  RemoteAccount? _account;
  bool _busy = false;
  bool _disposed = false;

  // растёт при disconnect: ответ на старый /register после сброса не сохраняем
  int _generation = 0;

  Future<void> _settled = Future.value();

  /// Завершается, когда закончилась фоновая работа, начатая в [load].
  @visibleForTesting
  Future<void> get settled => _settled;
  ConnectError? _error;

  RemoteAccount? get account => _account;
  bool get connected => _account != null;
  bool get busy => _busy;
  ConnectError? get error => _error;

  /// Клиент для запросов или null, если сервер не подключён.
  ApiClient? get api {
    final a = _account;
    if (a == null) return null;
    return ApiClient(baseUrl: a.baseUrl, token: a.token, client: _http);
  }

  Future<void> load() async {
    _account = await _store.load();
    notifyListeners();
    // Всё, что ходит в сеть, идёт фоном: load() ждёт запуск приложения.
    _settled = _syncInBackground();
    unawaited(_settled);
  }

  Future<void> _syncInBackground() async {
    try {
      await retryPendingDeletions(_http);
      if (_disposed) return;
      await _autoConnect();
    } catch (e) {
      debugPrint('Account sync failed: $e');
    }
  }

  /// Досылает удаления аккаунтов, которые не дошли до сервера (не было сети).
  static Future<void> retryPendingDeletions(http.Client client) async {
    final store = AccountStore();
    for (final a in await store.pendingDeletions()) {
      final api = ApiClient(baseUrl: a.baseUrl, token: a.token, client: client);
      if (await _tryDelete(api)) await store.removePendingDeletion(a.token);
    }
  }

  /// true — на сервере данных больше нет (удалили сейчас или раньше).
  static Future<bool> _tryDelete(ApiClient api) async {
    try {
      await api.delete('/account');
      return true;
    } on ApiException catch (e) {
      return e.status == 401;
    }
  }

  Future<void> _autoConnect() async {
    if (initialUrl.isEmpty) return;
    final stored = _account;
    // Учётку на локальном сервере разработки (localhost и т. п.) меняем на
    // сервер из сборки: иначе коуч и лента ходят на адрес, которого нет.
    final def = normalizeServerUrl(initialUrl);
    if (stored != null &&
        def != null &&
        stored.baseUrl != def &&
        _isLocal(stored.baseUrl) &&
        !_isLocal(def)) {
      if (await connect(initialUrl)) return;
    }
    if (_account == null) await connect(initialUrl);
  }

  static bool _isLocal(String url) {
    final host = Uri.tryParse(url)?.host ?? '';
    return host == 'localhost' ||
        host == '127.0.0.1' ||
        host == '10.0.2.2' ||
        host == '::1' ||
        host.endsWith('.local');
  }

  /// Подключается к серверу [url]. Если уже есть учётка на этом адресе, она
  /// сохраняется. Возвращает true при успехе.
  Future<bool> connect(String url) async {
    final base = normalizeServerUrl(url);
    if (base == null) {
      _error = ConnectError.invalidUrl;
      notifyListeners();
      return false;
    }
    if (_account?.baseUrl == base) return true;
    _busy = true;
    _error = null;
    notifyListeners();
    final client = ApiClient(baseUrl: base, client: _http);
    final gen = _generation;
    try {
      final j = await client.post('/register');
      if (gen != _generation || _disposed) return false;
      _account = RemoteAccount(
        baseUrl: base,
        userId: j['userId'] as String,
        token: j['token'] as String,
        nick: j['nick'] as String,
      );
      await _store.save(_account!);
      return true;
    } on ApiException catch (e) {
      _error = e.isNetwork ? ConnectError.network : ConnectError.server;
      return false;
    } catch (_) {
      _error = ConnectError.server;
      return false;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  /// Удаляет данные пользователя на сервере и локальную учётку. Если сервер
  /// недоступен, локально всё равно чистим, а токен откладываем и пробуем
  /// удалить ещё раз при следующем запуске.
  Future<void> deleteRemote() async {
    final a = _account;
    final client = api;
    if (a != null && client != null) {
      // сначала записываем намерение: если приложение убьют посреди запроса,
      // удаление не потеряется
      await _store.addPendingDeletion(a);
      if (await _tryDelete(client)) await _store.removePendingDeletion(a.token);
    }
    await disconnect();
  }

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _http.close();
    super.dispose();
  }

  Future<void> disconnect() async {
    _generation++;
    _account = null;
    _error = null;
    notifyListeners();
    await _store.clear();
  }
}
