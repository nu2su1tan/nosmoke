import 'package:flutter/cupertino.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nosmoke/app/app.dart';
import 'package:nosmoke/core/ui/app_button.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/fakes.dart';

Future<void> _start(
  WidgetTester tester, {
  Size size = const Size(390, 844),
}) async {
  tester.view.physicalSize = size * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({});
  await tester.pumpWidget(NoSmokeApp(services: makeServices()));
  await tester.pumpAndSettle();
}

Future<void> _next(WidgetTester tester) async {
  await tester.tap(find.byType(AppButton));
  await tester.pumpAndSettle();
}

AppButton _button(WidgetTester tester) =>
    tester.widget<AppButton>(find.byType(AppButton));

void main() {
  useRussianLocale();

  testWidgets('welcome explains the value and privacy before any question', (
    tester,
  ) async {
    await _start(tester);
    expect(find.textContaining('SOS'), findsOneWidget);
    expect(find.text('Всё хранится только на твоём телефоне'), findsOneWidget);
    // Приветствие не считается шагом.
    expect(find.text('01 / 06'), findsNothing);
    await _next(tester);
    expect(find.text('01 / 06'), findsOneWidget);
  });

  testWidgets('habit: both questions fit a small phone, steppers are exact', (
    tester,
  ) async {
    await _start(tester, size: const Size(320, 568));
    await _next(tester);
    // Вопрос про стаж виден без прокрутки, над кнопкой «Дальше».
    final years = find.byKey(const Key('onb-years'));
    expect(years.hitTestable(), findsOneWidget);
    expect(
      tester.getBottomLeft(years).dy,
      lessThan(tester.getTopLeft(find.byType(AppButton)).dy),
    );

    expect(find.text('15'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Больше').first);
    await tester.pump();
    expect(find.text('16'), findsOneWidget);

    // Склонение: 1 год, 2 года, 5 лет.
    expect(find.text('5 лет'), findsOneWidget);
    final less = find.descendant(
      of: years,
      matching: find.bySemanticsLabel('Меньше'),
    );
    for (var i = 0; i < 3; i++) {
      await tester.tap(less);
      await tester.pump();
    }
    expect(find.text('2 года'), findsOneWidget);
    await tester.tap(less);
    await tester.pump();
    expect(find.text('1 год'), findsOneWidget);
  });

  testWidgets('price: shows what cigarettes cost per month right away', (
    tester,
  ) async {
    await _start(tester);
    await _next(tester);
    await _next(tester);
    expect(find.byKey(const Key('onb-cost-now')), findsNothing);
    await pickCurrency(tester, code: 'RUB');
    await tester.enterText(find.byKey(const Key('price-field')), '200');
    await tester.pumpAndSettle();
    // 15 сигарет по 200 за 20 штук: 150 в день, 4 500 в месяц.
    expect(find.text('4 500 ₽ в месяц'), findsOneWidget);
  });

  testWidgets('optional steps do not push to skip, answers flip to Next', (
    tester,
  ) async {
    await _start(tester);
    await _next(tester);
    await _next(tester);
    await pickCurrency(tester, code: 'RUB');
    await _next(tester);

    expect(find.text('Почему ты хочешь бросить?'), findsOneWidget);
    expect(_button(tester).label, 'Пропустить');
    expect(_button(tester).style, AppButtonStyle.outlined);
    await tester.tap(find.text('Семья'));
    await tester.pump();
    expect(_button(tester).label, 'Дальше');
    expect(_button(tester).style, AppButtonStyle.filled);
    await _next(tester);

    expect(find.text('Когда тянет сильнее всего?'), findsOneWidget);
    expect(_button(tester).label, 'Пропустить');
    await tester.tap(find.text('Кофе'));
    await tester.pump();
    expect(_button(tester).label, 'Дальше');
  });

  testWidgets('mode: gradual shows the schedule, start date is human', (
    tester,
  ) async {
    await _start(tester);
    await _next(tester);
    await _next(tester);
    await pickCurrency(tester, code: 'RUB');
    await _next(tester);
    await _next(tester);
    await _next(tester);

    expect(find.text('Как будем бросать?'), findsOneWidget);
    await tester.tap(find.text('Постепенно'));
    await tester.pump();
    expect(
      find.text('Лимит в день по неделям: 12 → 9 → 6 → 3 → 0'),
      findsOneWidget,
    );
    await tester.tap(find.text('Завтра'));
    await tester.pump();
    await _next(tester);

    expect(find.text('Твой план готов'), findsOneWidget);
    expect(find.byKey(const Key('onb-year-savings')), findsOneWidget);
    expect(find.textContaining('Завтра, '), findsOneWidget);
    expect(find.text('12 → 9 → 6 → 3 → 0'), findsOneWidget);
    expect(find.byType(CupertinoSwitch), findsOneWidget);
  });
}
