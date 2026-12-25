// Smoke-тест на реальном устройстве или симуляторе (английский язык системы):
//   flutter test integration_test -d <device>
// Проходит онбординг, вкладки, SOS, настройки и «Начать заново» на настоящих
// нативных плагинах (уведомления, Health, шаринг, виджет).
import 'package:flutter/cupertino.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:nosmoke/core/ui/app_button.dart';
import 'package:nosmoke/main.dart' as app;
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _pumpFor(WidgetTester t, [int ms = 600]) async {
  for (var i = 0; i < ms ~/ 100; i++) {
    await t.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _next(WidgetTester t) async {
  await t.tap(find.byType(AppButton));
  await _pumpFor(t);
}

Future<void> _tab(WidgetTester t, String label) async {
  await t.tap(
    find.descendant(
      of: find.byType(CupertinoTabBar),
      matching: find.text(label),
    ),
  );
  await _pumpFor(t);
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('fresh install: onboarding → tabs → SOS → reset', (t) async {
    SharedPreferences.setMockInitialValues({});
    await (await SharedPreferences.getInstance()).clear();
    app.main();
    await _pumpFor(t, 3000);

    // Приветствие.
    expect(find.text('Start'), findsOneWidget);
    await _next(t);
    // Привычка → цена.
    await _next(t);
    await t.tap(find.byKey(const Key('currency-button')).first);
    await _pumpFor(t, 800);
    final usd = find.byKey(const Key('currency-USD')).first;
    await t.ensureVisible(usd);
    await _pumpFor(t, 300);
    await t.tap(usd);
    await _pumpFor(t, 800);
    await _next(t); // → причина
    await _next(t); // → триггеры
    await _next(t); // → способ
    await _next(t); // → итог
    // Системный запрос уведомлений в тесте не нажать: отказываемся от них.
    await t.tap(find.byKey(const Key('onb-reminders')));
    await _pumpFor(t, 400);
    await _next(t);
    await _pumpFor(t, 1500);

    // Главная.
    expect(find.text('Smoke-free'), findsWidgets);
    for (final tab in ['Diary', 'Health', 'Rewards', 'Settings', 'Home']) {
      await _tab(t, tab);
    }

    // SOS и возврат.
    await t.tap(find.text('I want to smoke — help'));
    await _pumpFor(t, 1500);
    expect(find.text('The craving will pass'), findsOneWidget);
    await t.tap(find.text('The craving passed'));
    await _pumpFor(t, 1000);
    await t.tap(find.text('Skip'));
    await _pumpFor(t, 1500);

    // Сброс данных.
    await _tab(t, 'Settings');
    final reset = find.text('Start over');
    await t.scrollUntilVisible(
      reset,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    // Дотягиваем до конца: последняя строка должна быть выше панели вкладок.
    await t.drag(find.byType(Scrollable).first, const Offset(0, -600));
    await _pumpFor(t, 600);
    expect(reset.hitTestable(), findsOneWidget);
    await t.tap(reset);
    await _pumpFor(t, 600);
    await t.tap(find.text('Delete'));
    await _pumpFor(t, 1500);
    expect(find.text("You've already taken the first step"), findsOneWidget);
  });
}
