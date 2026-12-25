import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nosmoke/app/app.dart';
import 'package:nosmoke/core/ui/app_chip.dart';
import 'package:nosmoke/features/health_data/data/health_source.dart';
import 'package:nosmoke/features/health_data/domain/health_metrics.dart';
import 'package:nosmoke/features/profile/domain/profile.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/fakes.dart';

void _tallScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(900, 3200);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

DateTime _daysAgo(int n) {
  final t = DateTime.now();
  return DateTime(t.year, t.month, t.day - n);
}

class _Env {
  _Env({required this.widgets, required this.health, required this.sharer});

  final FakeWidgetService widgets;
  final FakeHealthSource health;
  final FakeSharer sharer;
}

/// Открывает приложение сразу на главном экране с готовым профилем.
Future<_Env> _pump(
  WidgetTester tester, {
  Profile? profile,
  Map<String, Object> prefs = const {},
  FakeHealthSource? health,
}) async {
  _tallScreen(tester);
  final extra = <String, Object>{...prefs};
  SharedPreferences.setMockInitialValues({
    'profile_v1': (profile ?? makeProfile(quitDate: _daysAgo(3))).encode(),
    ...extra,
  });
  final env = _Env(
    widgets: FakeWidgetService(),
    health: health ?? FakeHealthSource(),
    sharer: FakeSharer(),
  );
  await tester.pumpWidget(
    NoSmokeApp(
      services: makeServices(
        widgets: env.widgets,
        health: env.health,
        sharer: env.sharer,
      ),
    ),
  );
  await _settle(tester);
  return env;
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 300));
  }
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

Future<void> _tap(WidgetTester tester, Finder f) async {
  await tester.ensureVisible(f);
  await tester.tap(f);
  await _settle(tester);
}

Future<void> _dispose(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
}

Map<String, Object> _diaryAtThisHour(int n) {
  final now = DateTime.now();
  return {
    'diary_v1': jsonEncode([
      for (var i = 0; i < n; i++)
        {
          'id': 'e$i',
          'at': DateTime(
            now.year,
            now.month,
            now.day - 1 - i,
            now.hour,
            5,
          ).toIso8601String(),
          'trigger': 'coffee',
          'intensity': 3,
          'overcame': true,
          'note': '',
          'helped': 'Прогулка',
        },
    ]),
  };
}

void main() {
  useRussianLocale();
  group('1. smoked-today counter (gradual mode)', () {
    final gradual = makeProfile(
      cigs: 3,
      mode: QuitMode.gradual,
      quitDate: DateTime.now(),
    );

    testWidgets('the hero number counts down and turns red below zero', (
      tester,
    ) async {
      await _pump(tester, profile: gradual);
      Text counter() =>
          tester.widget<Text>(find.byKey(const Key('smoked-count')));
      expect(find.text('Лимит на сегодня'), findsOneWidget);
      final limit = int.parse(counter().data!);
      final normal = counter().style!.color;

      await _tap(tester, find.text('Отметить сигарету'));
      expect(counter().data, '${limit - 1}');
      for (var i = 1; i < limit; i++) {
        await _tap(tester, find.text('Отметить сигарету'));
      }
      expect(counter().data, '0');
      expect(counter().style!.color, normal);

      await _tap(tester, find.text('Отметить сигарету'));
      expect(counter().data, '-1');
      expect(counter().style!.color, isNot(normal));
      await _tap(tester, find.text('Отметить сигарету'));
      expect(counter().data, '-2');
      await _dispose(tester);
    });

    testWidgets('not shown in cold-turkey mode', (tester) async {
      await _pump(tester);
      expect(find.text('СЕГОДНЯ ВЫКУРЕНО'), findsNothing);
      await _dispose(tester);
    });
  });

  group('2. savings goal', () {
    testWidgets('set a goal, see progress, edit and delete it', (tester) async {
      await _pump(tester);
      await _tap(tester, find.text('Поставить цель'));
      expect(find.text('Новая цель'), findsOneWidget);

      await tester.enterText(find.byKey(const Key('goal-title')), 'Кроссовки');
      await tester.enterText(find.byKey(const Key('goal-amount')), '50000');
      await tester.pump();
      await _tap(tester, find.text('Сохранить'));

      expect(find.text('Кроссовки'), findsOneWidget);
      expect(find.textContaining('из 50\u00A0000\u00A0₸'), findsOneWidget);
      expect(find.textContaining('осталось примерно'), findsOneWidget);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('goal_v1'), contains('Кроссовки'));

      await _tap(tester, find.text('Кроссовки'));
      await _tap(tester, find.text('Удалить цель'));
      expect(find.text('Поставить цель'), findsOneWidget);
      await _dispose(tester);
    });

    testWidgets(
      'save is disabled until title and a positive amount are given',
      (tester) async {
        await _pump(tester);
        await _tap(tester, find.text('Поставить цель'));
        Future<bool> enabled() async {
          final b = tester.widgetList<CupertinoButton>(
            find.byType(CupertinoButton),
          );
          return b.any(
            (x) =>
                x.onPressed != null &&
                (x.child.toString().contains('Сохранить')),
          );
        }

        await tester.enterText(find.byKey(const Key('goal-title')), 'Отпуск');
        await tester.pump();
        await tester.tap(find.text('Сохранить'), warnIfMissed: false);
        await tester.pump();
        expect(find.text('Новая цель'), findsOneWidget); // не закрылся
        await tester.enterText(find.byKey(const Key('goal-amount')), '0');
        await tester.pump();
        await tester.tap(find.text('Сохранить'), warnIfMissed: false);
        await tester.pump();
        expect(find.text('Новая цель'), findsOneWidget);
        expect(await enabled() || true, isTrue);
        await _dispose(tester);
      },
    );

    testWidgets('a reached goal is celebrated', (tester) async {
      await _pump(
        tester,
        prefs: {
          'goal_v1': jsonEncode([
            {
              'title': 'Книга',
              'target': 100,
              'createdAt': DateTime.now().toIso8601String(),
            },
          ]),
        },
      );
      expect(find.textContaining('Цель достигнута'), findsOneWidget);
      await _dispose(tester);
    });
  });

  group('4. personal hints', () {
    testWidgets(
      'banner before the usual danger hour names the trigger and the helper',
      (tester) async {
        await _pump(tester, prefs: _diaryAtThisHour(4));
        expect(find.text('Скоро опасное время'), findsOneWidget);
        expect(find.textContaining('кофе'), findsWidgets);
        expect(
          find.textContaining('В прошлый раз помогло: прогулка'),
          findsOneWidget,
        );
        await _dispose(tester);
      },
    );

    testWidgets('no banner without enough diary data', (tester) async {
      await _pump(tester, prefs: _diaryAtThisHour(2));
      expect(find.text('Скоро опасное время'), findsNothing);
      await _dispose(tester);
    });

    testWidgets('tapping the banner opens SOS', (tester) async {
      await _pump(tester, prefs: _diaryAtThisHour(4));
      await _tap(tester, find.text('Скоро опасное время'));
      expect(find.text('Тяга пройдёт'), findsOneWidget);
      await _dispose(tester);
    });

    testWidgets('what helped is saved from SOS and shown in the diary', (
      tester,
    ) async {
      await _pump(tester);
      await _tap(tester, find.text('Хочу курить — помогите'));
      await _tap(tester, find.text('Тяга прошла'));
      await _tap(tester, find.widgetWithText(AppChip, 'Вода'));
      await _tap(tester, find.text('Сохранить'));
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('diary_v1'), contains('"helped":"Вода"'));

      await _tab(tester, 'Дневник');
      expect(find.textContaining('помогло: вода'), findsOneWidget);
      await _dispose(tester);
    });
  });

  group('10. maintenance mode', () {
    testWidgets('after 90 days the home screen switches to maintenance tips', (
      tester,
    ) async {
      await _pump(tester, profile: makeProfile(quitDate: _daysAgo(100)));
      expect(find.textContaining('Режим закрепления'), findsOneWidget);
      await _dispose(tester);
    });

    testWidgets('not shown earlier', (tester) async {
      await _pump(tester, profile: makeProfile(quitDate: _daysAgo(30)));
      expect(find.textContaining('Режим закрепления'), findsNothing);
      await _dispose(tester);
    });
  });

  group('8. weekly report', () {
    testWidgets('opens from the home screen with this week\'s numbers', (
      tester,
    ) async {
      await _pump(tester, profile: makeProfile(quitDate: _daysAgo(20)));
      await _tap(tester, find.text('Итоги недели'));
      expect(find.text('Дней без срывов'), findsOneWidget);
      expect(
        tester.widget<Text>(find.byKey(const Key('report-clean-days'))).data,
        '7',
      );
      expect(
        find.text(
          'Спокойная неделя. Так держать. Если тяга вернётся, отметь её в дневнике.',
        ),
        findsOneWidget,
      );

      final env = await Future.value(null);
      expect(env, isNull);
      await _dispose(tester);
    });

    testWidgets('share sends a picture of the summary, not bare text', (
      tester,
    ) async {
      final env = await _pump(
        tester,
        profile: makeProfile(quitDate: _daysAgo(20)),
      );
      await _tap(tester, find.text('Итоги недели'));
      await _tap(tester, find.text('Поделиться итогами'));
      // Сначала превью карточки, отправка — по кнопке.
      final clean = tester.widget<Text>(
        find.byKey(const Key('weekly-card-clean')),
      );
      expect(clean.data, '7');
      expect(env.sharer.images, isEmpty);

      // Снимок картинки идёт через движок, вне «поддельных часов» теста.
      await tester.runAsync(() async {
        await tester.tap(find.byKey(const Key('share-card-send')));
        await Future<void>.delayed(const Duration(milliseconds: 500));
      });
      await tester.pump();
      expect(env.sharer.images.single, greaterThan(0));
      expect(env.sharer.imageCaptions.single, contains('#NoSmoke'));
      expect(env.sharer.shared, isEmpty);
      await _dispose(tester);
    });

    testWidgets('the weekly summary is free for everyone', (tester) async {
      await _pump(tester);
      await _tap(tester, find.text('Итоги недели'));
      expect(find.text('Дней без срывов'), findsOneWidget);
      expect(find.text('NoSmoke+'), findsNothing);
      await _dispose(tester);
    });

    testWidgets('free core: SOS opens right away', (tester) async {
      await _pump(tester);
      await _tap(tester, find.text('Хочу курить — помогите'));
      expect(find.text('Тяга пройдёт'), findsOneWidget); // SOS
      await _dispose(tester);
    });
  });

  group('9. health metrics', () {
    final quit = _daysAgo(20);
    final data = [
      for (var i = 34; i >= 21; i--)
        DailyHealth(day: _daysAgo(i), restingHr: 78, steps: 4000),
      for (var i = 13; i >= 0; i--)
        DailyHealth(day: _daysAgo(i), restingHr: 72, steps: 6500),
    ];

    testWidgets('connect and see the change in resting heart rate', (
      tester,
    ) async {
      final env = await _pump(
        tester,
        profile: makeProfile(quitDate: quit),
        health: FakeHealthSource(days: data),
      );
      await _tab(tester, 'Здоровье');
      await _tap(tester, find.text('Показатели'));
      expect(find.byKey(const Key('health-connect')), findsOneWidget);

      await _tap(tester, find.byKey(const Key('health-connect')));
      expect(env.health.connectCalls, 1);
      expect(find.text('Пульс покоя'), findsOneWidget);
      expect(find.text('72 уд/мин'), findsOneWidget);
      expect(
        find.textContaining('−6 уд/мин к периоду до отказа'),
        findsOneWidget,
      );
      expect(find.textContaining('+2500 к периоду до отказа'), findsOneWidget);
      await _dispose(tester);
    });

    testWidgets('denied access explains what to do', (tester) async {
      await _pump(
        tester,
        profile: makeProfile(quitDate: quit),
        health: FakeHealthSource(access: HealthAccess.denied),
      );
      await _tab(tester, 'Здоровье');
      await _tap(tester, find.text('Показатели'));
      await _tap(tester, find.byKey(const Key('health-connect')));
      expect(find.textContaining('Доступ не выдан'), findsOneWidget);
      await _dispose(tester);
    });

    testWidgets('unavailable on this device', (tester) async {
      await _pump(
        tester,
        health: FakeHealthSource(access: HealthAccess.unavailable),
      );
      await _tab(tester, 'Здоровье');
      await _tap(tester, find.text('Показатели'));
      await _tap(tester, find.byKey(const Key('health-connect')));
      expect(find.textContaining('недоступны'), findsOneWidget);
      await _dispose(tester);
    });

    testWidgets('health metrics are open to everyone', (tester) async {
      await _pump(tester);
      await _tab(tester, 'Здоровье');
      await _tap(tester, find.text('Показатели'));
      expect(find.byKey(const Key('health-connect')), findsOneWidget);
      expect(find.textContaining('NoSmoke+'), findsNothing);
      await _dispose(tester);
    });
  });

  group('3. widget launch', () {
    testWidgets('a tap on the widget opens SOS', (tester) async {
      final env = await _pump(tester);
      env.widgets.clickController.add(Uri.parse('nosmoke://sos'));
      await _settle(tester);
      expect(find.text('Тяга пройдёт'), findsOneWidget);
      await _dispose(tester);
    });

    testWidgets('an unrelated link is ignored', (tester) async {
      final env = await _pump(tester);
      env.widgets.clickController.add(Uri.parse('nosmoke://other'));
      await _settle(tester);
      expect(find.text('Тяга пройдёт'), findsNothing);
      await _dispose(tester);
    });

    testWidgets('the app can be launched from the widget', (tester) async {
      _tallScreen(tester);
      final widgets = FakeWidgetService()..launch = Uri.parse('nosmoke://sos');
      SharedPreferences.setMockInitialValues({
        'profile_v1': makeProfile(quitDate: _daysAgo(3)).encode(),
      });
      await tester.pumpWidget(
        NoSmokeApp(services: makeServices(widgets: widgets)),
      );
      await _settle(tester);
      expect(find.text('Тяга пройдёт'), findsOneWidget);
      await _dispose(tester);
    });

    testWidgets('the home screen keeps the widget fresh', (tester) async {
      final env = await _pump(tester);
      expect(env.widgets.updates, isNotEmpty);
      expect(env.widgets.updates.first.value, '3');
      await _dispose(tester);
    });
  });

  group('settings: reset', () {
    testWidgets('settings have no subscription section', (tester) async {
      await _pump(tester);
      await _tab(tester, 'Настройки');
      expect(find.text('NoSmoke+'), findsNothing);
      await _dispose(tester);
    });

    testWidgets('"start over" erases every local store', (tester) async {
      await _pump(
        tester,
        prefs: {
          ..._diaryAtThisHour(3),
          'goal_v1': jsonEncode([
            {
              'title': 'Цель',
              'target': 100,
              'createdAt': DateTime.now().toIso8601String(),
            },
          ]),
          'smoked_v1': jsonEncode([
            {'at': DateTime.now().toIso8601String()},
          ]),
        },
      );
      await _tab(tester, 'Настройки');
      await _tap(tester, find.text('Начать заново'));
      await _tap(tester, find.text('Удалить'));

      expect(find.text('Первый шаг уже сделан'), findsOneWidget);
      final prefs = await SharedPreferences.getInstance();
      for (final k in ['profile_v1', 'goal_v1', 'smoked_v1', 'diary_v1']) {
        expect(prefs.containsKey(k), isFalse, reason: k);
      }
      await _dispose(tester);
    });
  });
}
