import 'package:flutter/cupertino.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nosmoke/app/app.dart';
import 'package:nosmoke/core/services/analytics_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/fakes.dart';

void main() {
  group('consent', () {
    test('EU, UK and CH default to off; elsewhere on', () {
      for (final c in ['DE', 'FR', 'ES', 'GB', 'CH', 'NO', 'de']) {
        expect(defaultAnalyticsConsent(c), isFalse, reason: c);
      }
      for (final c in ['KZ', 'RU', 'US', 'IN', 'BR', 'TR', null]) {
        expect(defaultAnalyticsConsent(c), isTrue, reason: '$c');
      }
    });

    test(
      'events pass only while consent is on, and the choice persists',
      () async {
        SharedPreferences.setMockInitialValues({});
        final inner = FakeAnalytics(available: true);
        final a = await ConsentAnalytics.load(inner, countryCode: 'DE');
        expect(a.enabled, isFalse);
        expect(inner.enabled, isFalse);
        a.log('x');
        expect(inner.events, isEmpty);

        await a.setEnabled(true);
        a.log('y', {'n': 1});
        expect(inner.events, ['y {n: 1}']);

        // новый запуск: сохранённый выбор важнее страны по умолчанию
        final again = await ConsentAnalytics.load(
          FakeAnalytics(),
          countryCode: 'DE',
        );
        expect(again.enabled, isTrue);
        await again.setEnabled(false);
        final third = await ConsentAnalytics.load(
          FakeAnalytics(),
          countryCode: 'KZ',
        );
        expect(third.enabled, isFalse);
      },
    );

    test('without Firebase the app gets a silent no-op', () async {
      final a = await createAnalytics();
      expect(a.available, isFalse);
      a.log('anything'); // не падает
    });
  });

  testWidgets(
    'settings: the privacy switch is shown only when analytics exist, and flips consent',
    (tester) async {
      useRussianLocale();
      tester.view.physicalSize = const Size(900, 3000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final profile = makeProfile(
        quitDate: DateTime.now().subtract(const Duration(days: 3)),
      );
      SharedPreferences.setMockInitialValues({'profile_v1': profile.encode()});
      final analytics = FakeAnalytics(available: true);
      await tester.pumpWidget(
        NoSmokeApp(services: makeServices(analytics: analytics)),
      );
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 120));
      }
      await tester.tap(
        find.descendant(
          of: find.byType(CupertinoTabBar),
          matching: find.text('Настройки'),
        ),
      );
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 120));
      }
      final sw = find.byKey(const Key('analytics-switch'));
      await tester.ensureVisible(sw);
      expect(tester.widget<CupertinoSwitch>(sw).value, isTrue);
      await tester.tap(sw);
      await tester.pump();
      expect(analytics.enabled, isFalse);
      expect(tester.widget<CupertinoSwitch>(sw).value, isFalse);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    },
  );

  testWidgets('settings: no privacy switch without analytics', (tester) async {
    useRussianLocale();
    tester.view.physicalSize = const Size(900, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final profile = makeProfile(
      quitDate: DateTime.now().subtract(const Duration(days: 3)),
    );
    SharedPreferences.setMockInitialValues({'profile_v1': profile.encode()});
    await tester.pumpWidget(NoSmokeApp(services: makeServices()));
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 120));
    }
    await tester.tap(
      find.descendant(
        of: find.byType(CupertinoTabBar),
        matching: find.text('Настройки'),
      ),
    );
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 120));
    }
    expect(find.byKey(const Key('analytics-switch')), findsNothing);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });
}
