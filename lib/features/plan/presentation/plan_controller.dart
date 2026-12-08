import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/purchase_service.dart';
import '../domain/entitlements.dart';

/// Права доступа. Если подписка выключена флагом ([paywall] == false), доступно всё.
///
/// Статус хранится на телефоне, чтобы приложение работало без сети, и
/// уточняется у магазина при запуске и при каждом изменении: закончившаяся,
/// отменённая или возвращённая подписка выключается.
class PlanController extends ChangeNotifier {
  PlanController(this._service, {bool? paywall})
    : paywall = paywall ?? paywallEnabled {
    _sub = _service.premiumChanges.listen(_setPremium);
  }

  static const _key = 'premium_v1';

  final PurchaseService _service;
  final bool paywall;
  StreamSubscription<bool>? _sub;
  bool _disposed = false;

  bool _premium = false;
  List<PremiumProduct> _products = [];
  bool _loading = false;

  bool get isPremium => _premium;
  List<PremiumProduct> get products => List.unmodifiable(_products);
  bool get loading => _loading;

  bool can(PremiumFeature f) => !paywall || _premium;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _premium = prefs.getBool(_key) ?? false;
    notifyListeners();
    // Сеть не задерживает запуск: статус уточняется фоном.
    if (paywall) unawaited(refreshStatus());
  }

  /// Спрашивает у магазина, активна ли подписка. Без сети статус не меняется.
  Future<void> refreshStatus() async {
    final active = await _service.status();
    if (active != null) await _setPremium(active);
  }

  Future<void> loadProducts() async {
    _loading = true;
    notifyListeners();
    try {
      _products = await _service.products();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<PurchaseOutcome> buy(String id) async {
    final r = await _service.buy(id);
    if (r == PurchaseOutcome.purchased) await _setPremium(true);
    return r;
  }

  /// Активна ли подписка после восстановления; null — магазин недоступен.
  Future<bool?> restore() async {
    final active = await _service.restore();
    if (active != null) await _setPremium(active);
    return active;
  }

  Future<void> _setPremium(bool v) async {
    if (_disposed || _premium == v) return;
    _premium = v;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_key, v);
  }

  Future<void> clear() async {
    _premium = false;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }

  @override
  void dispose() {
    // Сервис покупок общий для всех сессий (живёт в Services): после смены
    // плана сессия пересоздаётся, и новой нужен живой поток покупок.
    _disposed = true;
    _sub?.cancel();
    super.dispose();
  }
}
