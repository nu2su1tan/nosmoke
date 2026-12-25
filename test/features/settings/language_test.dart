import 'package:flutter/cupertino.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nosmoke/app/app.dart';
import 'package:nosmoke/features/settings/domain/app_language.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/fakes.dart';

void _tall(WidgetTester tester) {
  tester.view.physicalSize = const Size(900, 2600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 300));
  }
}

Future<void> _pump(
  WidgetTester tester, [
  Map<String, Object> prefs = const {},
]) async {
  _tall(tester);
  SharedPreferences.setMockInitialValues({
    'profile_v1': makeProfile(
      quitDate: DateTime.now().subtract(const Duration(days: 3)),
    ).encode(),
    ...prefs,
  });
  await tester.pumpWidget(NoSmokeApp(services: makeServices()));
  await _settle(tester);
}

Future<void> _tab(WidgetTester tester, String label) async {
  await tester.tap(
    find.descendant(
      of: find.byType(CupertinoTabBar),
      matching: find.text(label),
    ),
  );
  await _settle(tester);
}

Future<void> _chooseLanguage(WidgetTester tester, AppLanguage l) async {
  await tester.ensureVisible(find.byKey(const Key('language-row')));
  await tester.tap(find.byKey(const Key('language-row')));
  await _settle(tester);
  await tester.tap(find.byKey(Key('language-${l.name}')));
  await _settle(tester);
}

void main() {
  useRussianLocale();

  testWidgets('language can be switched in settings and applies at once', (
    tester,
  ) async {
    await _pump(tester);
    await _tab(tester, 'Настройки');
    expect(find.text('Как в системе'), findsOneWidget);

    await _chooseLanguage(tester, AppLanguage.en);
    // Интерфейс сразу на английском, вкладка осталась на настройках.
    expect(find.text('App language'), findsOneWidget);
    expect(find.text('English'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(CupertinoTabBar),
        matching: find.text('Settings'),
      ),
      findsOneWidget,
    );
    expect(
      (await SharedPreferences.getInstance()).getString('app_language_v1'),
      'en',
    );

    // Другие вкладки тоже обновились.
    await _tab(tester, 'Home');
    expect(find.text('Smoke-free'), findsOneWidget);
    expect(find.text('Без сигарет'), findsNothing);
  });

  testWidgets('the chosen language is restored on the next launch', (
    tester,
  ) async {
    await _pump(tester, {'app_language_v1': 'kk'});
    // Устройство на русском, а в настройках казахский.
    expect(find.text('Басты бет'), findsWidgets);
    expect(find.text('Главная'), findsNothing);
  });

  testWidgets('"system" follows the device language again', (tester) async {
    await _pump(tester, {'app_language_v1': 'en'});
    await _tab(tester, 'Settings');
    await _chooseLanguage(tester, AppLanguage.system);
    expect(find.text('Настройки'), findsWidgets);
    expect(
      (await SharedPreferences.getInstance()).containsKey('app_language_v1'),
      isFalse,
    );
  });

  testWidgets('a broken saved value falls back to the device language', (
    tester,
  ) async {
    await _pump(tester, {'app_language_v1': 'klingon'});
    expect(find.text('Главная'), findsWidgets);
  });

  testWidgets('"start over" keeps the chosen language', (tester) async {
    await _pump(tester, {'app_language_v1': 'en'});
    await _tab(tester, 'Settings');
    await tester.ensureVisible(find.text('Start over'));
    await tester.tap(find.text('Start over'));
    await _settle(tester);
    await tester.tap(find.text('Delete'));
    await _settle(tester);
    // Онбординг тоже на выбранном английском.
    expect(find.text("You've already taken the first step"), findsOneWidget);
    expect(
      (await SharedPreferences.getInstance()).getString('app_language_v1'),
      'en',
    );
  });
}
