import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

import '../domain/entitlements.dart';

/// Чем закончилась попытка покупки.
enum PurchaseOutcome {
  /// Подписка оформлена.
  purchased,

  /// Человек сам закрыл окно оплаты.
  cancelled,

  /// Оплата ждёт подтверждения (например, «Попросить купить» в семье).
  pending,

  /// Магазин или сеть недоступны.
  failed,
}

abstract class PurchaseService {
  /// Эмитит актуальный статус подписки: true — активна, false — закончилась
  /// или отменена. Приходит после покупки, продления, отмены, возврата.
  Stream<bool> get premiumChanges;

  /// Текущий статус подписки; null — узнать не удалось (нет сети).
  Future<bool?> status();

  Future<List<PremiumProduct>> products();

  /// Анонимный id покупателя (для проверки подписки на нашем сервере).
  Future<String?> appUserId();

  Future<PurchaseOutcome> buy(String productId);

  /// Восстанавливает покупки. Возвращает, активна ли подписка; null — ошибка.
  Future<bool?> restore();

  void dispose();
}

/// Публичные SDK-ключи RevenueCat (не секретные, начинаются с appl_ / goog_):
/// flutter build ... --dart-define=RC_IOS_KEY=appl_... --dart-define=RC_ANDROID_KEY=goog_...
const revenueCatIosKey = String.fromEnvironment('RC_IOS_KEY');
const revenueCatAndroidKey = String.fromEnvironment('RC_ANDROID_KEY');

/// Право доступа в RevenueCat, к которому привязаны обе подписки.
const premiumEntitlement = 'premium';

/// Ключ RevenueCat для текущей платформы или пустая строка.
String get revenueCatKey => switch (defaultTargetPlatform) {
  TargetPlatform.iOS || TargetPlatform.macOS => revenueCatIosKey,
  TargetPlatform.android => revenueCatAndroidKey,
  _ => '',
};

/// Сервис покупок для сборки: RevenueCat, если задан ключ, иначе заглушка
/// (магазин в пейволе будет «недоступен»).
PurchaseService createPurchaseService() {
  if (kIsWeb || revenueCatKey.isEmpty) {
    debugPrint(
      'PAYWALL включён, но нет ключа RevenueCat (RC_IOS_KEY / '
      'RC_ANDROID_KEY): покупки недоступны.',
    );
    return NoPurchaseService();
  }
  return RevenueCatPurchaseService(revenueCatKey);
}

/// Покупки через App Store / Google Play, а учёт подписок — в RevenueCat:
/// он проверяет чеки на своём сервере и знает о продлениях, отменах и
/// возвратах, поэтому подписка снимается, когда закончилась.
class RevenueCatPurchaseService implements PurchaseService {
  RevenueCatPurchaseService(String apiKey) {
    _ready = _configure(apiKey);
  }

  late final Future<bool> _ready;
  final _controller = StreamController<bool>.broadcast();
  final Map<String, StoreProduct> _cache = {};

  Future<bool> _configure(String apiKey) async {
    try {
      await Purchases.configure(PurchasesConfiguration(apiKey));
      Purchases.addCustomerInfoUpdateListener(_onInfo);
      return true;
    } catch (e) {
      debugPrint('RevenueCat setup failed: $e');
      return false;
    }
  }

  static bool _active(CustomerInfo info) =>
      info.entitlements.active.containsKey(premiumEntitlement);

  void _onInfo(CustomerInfo info) {
    if (!_controller.isClosed) _controller.add(_active(info));
  }

  @override
  Stream<bool> get premiumChanges => _controller.stream;

  @override
  Future<bool?> status() async {
    if (!await _ready) return null;
    try {
      return _active(await Purchases.getCustomerInfo());
    } catch (e) {
      debugPrint('Subscription status failed: $e');
      return null;
    }
  }

  @override
  Future<List<PremiumProduct>> products() async {
    if (!await _ready) return [];
    try {
      final list = await Purchases.getProducts(premiumProductIds.toList());
      _cache.clear();
      for (final p in list) {
        // На Android идентификатор подписки — «товар:базовый-план».
        _cache[p.identifier.split(':').first] = p;
      }
      return [
        for (final id in premiumProductIds)
          if (_cache[id] case final p?)
            PremiumProduct(id: id, title: p.title, price: p.priceString),
      ];
    } catch (e) {
      debugPrint('Products failed: $e');
      return [];
    }
  }

  @override
  Future<String?> appUserId() async {
    if (!await _ready) return null;
    try {
      return await Purchases.appUserID;
    } catch (e) {
      debugPrint('App user id failed: $e');
      return null;
    }
  }

  @override
  Future<PurchaseOutcome> buy(String productId) async {
    final p = _cache[productId];
    if (p == null || !await _ready) return PurchaseOutcome.failed;
    try {
      final r = await Purchases.purchase(PurchaseParams.storeProduct(p));
      final active = _active(r.customerInfo);
      _onInfo(r.customerInfo);
      return active ? PurchaseOutcome.purchased : PurchaseOutcome.failed;
    } on PlatformException catch (e) {
      return switch (PurchasesErrorHelper.getErrorCode(e)) {
        PurchasesErrorCode.purchaseCancelledError => PurchaseOutcome.cancelled,
        PurchasesErrorCode.paymentPendingError => PurchaseOutcome.pending,
        _ => PurchaseOutcome.failed,
      };
    } catch (e) {
      debugPrint('Buy failed: $e');
      return PurchaseOutcome.failed;
    }
  }

  @override
  Future<bool?> restore() async {
    if (!await _ready) return null;
    try {
      final info = await Purchases.restorePurchases();
      _onInfo(info);
      return _active(info);
    } catch (e) {
      debugPrint('Restore failed: $e');
      return null;
    }
  }

  @override
  void dispose() {
    Purchases.removeCustomerInfoUpdateListener(_onInfo);
    _controller.close();
  }
}

/// Заглушка: используется, пока подписка выключена флагом или нет ключа.
class NoPurchaseService implements PurchaseService {
  @override
  Stream<bool> get premiumChanges => const Stream.empty();

  @override
  Future<bool?> status() async => null;

  @override
  Future<List<PremiumProduct>> products() async => [];

  @override
  Future<String?> appUserId() async => null;

  @override
  Future<PurchaseOutcome> buy(String productId) async => PurchaseOutcome.failed;

  @override
  Future<bool?> restore() async => null;

  @override
  void dispose() {}
}
