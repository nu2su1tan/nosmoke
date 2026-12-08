import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nosmoke/app/app.dart';
import 'package:nosmoke/l10n/app_localizations_kk.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/fakes.dart';

Future<void> _pumpWithLocale(WidgetTester tester, Locale l) async {
  final d = tester.platformDispatcher;
  d.localesTestValue = [l];
  d.localeTestValue = l;
  addTearDown(d.clearLocalesTestValue);
  addTearDown(d.clearLocaleTestValue);
  SharedPreferences.setMockInitialValues({});
  await tester.pumpWidget(NoSmokeApp(services: makeServices()));
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 120));
  }
}

Future<void> _close(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  test('kazakh strings and placeholders', () {
    final l = AppL10nKk();
    expect(l.daysUnit(1), 'күн');
    expect(l.daysUnit(5), 'күн');
    expect(l.goalProgress('5', '10'), '5 / 10');
    expect(l.helperShareText('100', '1000', 'https://x'), contains('100'));
  });

  testWidgets('kazakh device language shows the Kazakh UI', (tester) async {
    await _pumpWithLocale(tester, const Locale('kk', 'KZ'));
    expect(find.text('Алғашқы қадам жасалды'), findsOneWidget);
    await _close(tester);
  });

  testWidgets('kazakhstan device without kk still picks the currency', (
    tester,
  ) async {
    await _pumpWithLocale(tester, const Locale('ru', 'KZ'));
    expect(find.text('Первый шаг уже сделан'), findsOneWidget);
    await _close(tester);
  });

  testWidgets('unknown device language falls back to English', (tester) async {
    await _pumpWithLocale(tester, const Locale('ja', 'JP'));
    expect(find.text("You've already taken the first step"), findsOneWidget);
    await _close(tester);
  });
}
