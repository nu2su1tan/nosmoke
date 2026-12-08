import 'dart:convert';
import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nosmoke/app/app.dart';
import 'package:nosmoke/app/features.dart';
import 'package:nosmoke/core/ui/app_button.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/fakes.dart';

final _cyrillic = RegExp('[а-яА-ЯёЁ]');

/// Все тексты на экране, включая подписи (Semantics) и вложенные TextSpan.
List<String> _texts(WidgetTester tester) => [
  for (final t in tester.widgetList<Text>(find.byType(Text)))
    t.data ?? t.textSpan?.toPlainText() ?? '',
  for (final f in tester.widgetList<TextField>(find.byType(TextField)))
    f.decoration?.hintText ?? '',
];

void _noCyrillic(WidgetTester tester, String where) {
  // «сом» — название валюты Кыргызстана, а не непереведённый текст.
  final bad = _texts(
    tester,
  ).where((t) => t != 'сом' && _cyrillic.hasMatch(t)).toList();
  expect(
    bad,
    isEmpty,
    reason: 'Русский текст в английском интерфейсе ($where)',
  );
}

void _setEnglish(WidgetTester tester) {
  final d = tester.platformDispatcher;
  d.localesTestValue = const [Locale('en', 'GB')];
  d.localeTestValue = const Locale('en', 'GB');
  addTearDown(d.clearLocalesTestValue);
  addTearDown(d.clearLocaleTestValue);
  tester.view.physicalSize = const Size(900, 2600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 120));
  }
}

Future<void> _tap(WidgetTester tester, Finder f) async {
  await tester.tap(f.first);
  await _settle(tester);
}

Future<void> _tab(WidgetTester tester, String label) => _tap(
  tester,
  find.descendant(of: find.byType(CupertinoTabBar), matching: find.text(label)),
);

Future<void> _dispose(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 1));
}

Set<String> _keys(String path) =>
    (jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>).keys
        .where((k) => !k.startsWith('@'))
        .toSet();

void main() {
  testWidgets('english: onboarding has no Russian text on any step', (
    tester,
  ) async {
    _setEnglish(tester);
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(NoSmokeApp(services: makeServices()));
    await _settle(tester);
    expect(find.text("You've already taken the first step"), findsOneWidget);
    _noCyrillic(tester, 'welcome');
    // GB: валюта подставилась по стране, поле цены уже заполнено.
    for (var step = 1; step <= 6; step++) {
      await _tap(tester, find.byType(AppButton));
      _noCyrillic(tester, 'onboarding step $step');
    }
    expect(find.text('Your plan is ready'), findsOneWidget);
    await _dispose(tester);
  });

  testWidgets('english: every main screen is free of Russian text', (
    tester,
  ) async {
    _setEnglish(tester);
    final profile = makeProfile(
      quitDate: DateTime.now().subtract(const Duration(days: 3)),
      motivationText: 'my daughter',
      currency: '£',
    );
    SharedPreferences.setMockInitialValues({'profile_v1': profile.encode()});
    await tester.pumpWidget(NoSmokeApp(services: makeServices()));
    await _settle(tester);

    expect(find.text('Smoke-free'), findsOneWidget);
    _noCyrillic(tester, 'home');

    // SOS и запись о победе над тягой попадают в дневник.
    await _tap(tester, find.text('I want to smoke — help'));
    _noCyrillic(tester, 'sos');
    await _tap(tester, find.text('The craving passed'));
    _noCyrillic(tester, 'sos: log');
    await _tap(tester, find.text('Skip'));

    await _tab(tester, 'Diary');
    _noCyrillic(tester, 'diary');
    await _tap(tester, find.byKey(const Key('diary-add')));
    _noCyrillic(tester, 'diary: new entry');
    Navigator.of(tester.element(find.byType(Scaffold).first)).maybePop();
    await _settle(tester);

    await _tab(tester, 'Health');
    _noCyrillic(tester, 'health timeline');
    await _tap(tester, find.text('Metrics'));
    _noCyrillic(tester, 'health metrics');

    await _tab(tester, communityEnabled ? 'Community' : 'Rewards');
    _noCyrillic(tester, 'rewards');

    await _tab(tester, 'Settings');
    _noCyrillic(tester, 'settings');

    await _tab(tester, 'Home');
    await _tap(tester, find.text('Weekly summary'));
    _noCyrillic(tester, 'weekly report');
    await _dispose(tester);
  });

  test('every ARB key exists in both languages', () {
    // Если ключ добавили только в одном файле, gen-l10n выдаёт предупреждение,
    // а в приложении появится пустая строка. Проверяем файлы напрямую.
    final en = _keys('lib/l10n/app_en.arb');
    final ru = _keys('lib/l10n/app_ru.arb');
    final kk = _keys('lib/l10n/app_kk.arb');
    expect(en.difference(ru), isEmpty, reason: 'нет в ru');
    expect(ru.difference(en), isEmpty, reason: 'нет в en');
    expect(en.difference(kk), isEmpty, reason: 'нет в kk');
    expect(kk.difference(en), isEmpty, reason: 'лишние ключи в kk');
  });
}
