import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nosmoke/features/plan/data/purchase_service.dart';
import 'package:nosmoke/features/plan/domain/entitlements.dart';
import 'package:nosmoke/features/plan/presentation/plan_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/fakes.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  late FakePurchaseService store;
  setUp(() => store = FakePurchaseService());

  test('paywall disabled: everything is available for free', () {
    final plan = PlanController(store, paywall: false);
    for (final f in PremiumFeature.values) {
      expect(plan.can(f), isTrue, reason: '$f');
    }
    plan.dispose();
  });

  test('purchases still arrive after the session is recreated', () async {
    // Сервис покупок общий; после смены плана старый контроллер закрывается.
    final old = PlanController(store, paywall: true);
    await old.load();
    old.dispose();
    final plan = PlanController(store, paywall: true);
    await plan.load();
    store.completePurchase();
    await Future<void>.delayed(Duration.zero);
    expect(plan.isPremium, isTrue);
    plan.dispose();
  });

  test('paywall enabled: premium features are locked until purchase', () async {
    final plan = PlanController(store, paywall: true);
    await plan.load();
    for (final f in PremiumFeature.values) {
      expect(plan.can(f), isFalse, reason: '$f');
    }

    store.completePurchase();
    await Future<void>.delayed(Duration.zero);
    expect(plan.isPremium, isTrue);
    for (final f in PremiumFeature.values) {
      expect(plan.can(f), isTrue, reason: '$f');
    }
  });

  test('premium is remembered across launches and can be cleared', () async {
    final plan = PlanController(store, paywall: true);
    store.completePurchase();
    await Future<void>.delayed(Duration.zero);

    final next = PlanController(FakePurchaseService(), paywall: true);
    await next.load();
    expect(next.isPremium, isTrue);

    await next.clear();
    final after = PlanController(FakePurchaseService(), paywall: true);
    await after.load();
    expect(after.isPremium, isFalse);
    plan.dispose();
  });

  test('products load; buy and restore go to the store', () async {
    final plan = PlanController(store, paywall: true);
    await plan.loadProducts();
    expect(plan.products.map((p) => p.id), premiumProductIds);
    expect(plan.loading, isFalse);

    expect(await plan.buy('nosmoke_premium_yearly'), PurchaseOutcome.purchased);
    expect(plan.isPremium, isTrue);
    expect(await plan.restore(), isTrue);
    expect(store.bought, ['nosmoke_premium_yearly']);
    expect(store.restores, 1);
  });

  test('a cancelled or pending purchase does not unlock anything', () async {
    final plan = PlanController(store, paywall: true);
    await plan.loadProducts();
    store.outcome = PurchaseOutcome.cancelled;
    expect(
      await plan.buy('nosmoke_premium_monthly'),
      PurchaseOutcome.cancelled,
    );
    store.outcome = PurchaseOutcome.pending;
    expect(await plan.buy('nosmoke_premium_monthly'), PurchaseOutcome.pending);
    expect(plan.isPremium, isFalse);
    plan.dispose();
  });

  test('an expired subscription is turned off', () async {
    final plan = PlanController(store, paywall: true);
    store.completePurchase();
    await Future<void>.delayed(Duration.zero);
    expect(plan.isPremium, isTrue);

    store.expire();
    await Future<void>.delayed(Duration.zero);
    expect(plan.isPremium, isFalse);
    expect(plan.can(PremiumFeature.coach), isFalse);
    plan.dispose();
  });

  test('on launch the store status replaces the saved one', () async {
    SharedPreferences.setMockInitialValues({'premium_v1': true});
    store.active = false; // подписка закончилась, пока приложение было закрыто
    final plan = PlanController(store, paywall: true);
    await plan.load();
    await Future<void>.delayed(Duration.zero);
    expect(plan.isPremium, isFalse);
    plan.dispose();
  });

  test('offline launch keeps the saved status', () async {
    SharedPreferences.setMockInitialValues({'premium_v1': true});
    store.active = null;
    final plan = PlanController(store, paywall: true);
    await plan.load();
    await Future<void>.delayed(Duration.zero);
    expect(plan.isPremium, isTrue);
    expect(await plan.restore(), isNull);
    expect(plan.isPremium, isTrue);
    plan.dispose();
  });

  test('restore with nothing to restore reports false', () async {
    store.active = false;
    final plan = PlanController(store, paywall: true);
    expect(await plan.restore(), isFalse);
    expect(plan.isPremium, isFalse);
    plan.dispose();
  });

  test('a free core is never gated', () {
    // SOS, счётчик, дневник, срывы, челленджи и напоминания не входят в подписку.
    // Платные только подробная аналитика, планы «если — то», вторая и
    // следующие цели и запись голосового послания: сам дневник, его
    // закономерности, SOS, одна цель и прослушивание послания бесплатны.
    expect(PremiumFeature.values.map((f) => f.name).toSet(), {
      'cravingAnalytics',
      'copingPlans',
      'coach',
      'savingsGoals',
      'voiceMessage',
      'sosCustom',
      'doctorReport',
      'appearance',
      'program',
      'weeklyReport',
      'widgets',
      'healthMetrics',
    });
  });

  test('every feature is sold on both iOS and Android', () {
    for (final p in [TargetPlatform.iOS, TargetPlatform.android]) {
      debugDefaultTargetPlatformOverride = p;
      expect(PremiumFeature.available, PremiumFeature.values, reason: '$p');
    }
    debugDefaultTargetPlatformOverride = null;
  });
}
