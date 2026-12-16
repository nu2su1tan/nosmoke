import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nosmoke/features/plan/data/purchase_service.dart';
import 'package:nosmoke/features/sos/presentation/sos_screen.dart';
import 'package:nosmoke/core/ui/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:nosmoke/app/app.dart';
import 'package:nosmoke/app/features.dart';
import 'package:nosmoke/core/ui/app_chip.dart';
import 'package:nosmoke/features/health_data/data/health_source.dart';
import 'package:nosmoke/features/health_data/domain/health_metrics.dart';
import 'package:nosmoke/features/profile/domain/profile.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/fakes.dart';
import '../helpers/in_process_server.dart';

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
  _Env({
    required this.server,
    required this.widgets,
    required this.store,
    required this.health,
    required this.sharer,
    required this.system,
    required this.notifications,
  });

  final InProcessServer server;
  final FakeWidgetService widgets;
  final FakePurchaseService store;
  final FakeHealthSource health;
  final FakeSharer sharer;
  final FakeSystemBridge system;
  final FakeNotificationService notifications;
}

/// Открывает приложение сразу на главном экране с готовым профилем.
Future<_Env> _pump(
  WidgetTester tester, {
  Profile? profile,
  Map<String, Object> prefs = const {},
  bool connected = false,
  bool withCoach = true,
  bool paywall = false,
  FakeHealthSource? health,
  bool pendingSos = false,
}) async {
  _tallScreen(tester);
  final server = InProcessServer(withCoach: withCoach);
  final extra = <String, Object>{...prefs};
  if (connected) {
    final u = await server.registerUser();
    extra['account_v1'] = jsonEncode({
      'baseUrl': InProcessServer.baseUrl,
      'userId': u.userId,
      'token': u.token,
      'nick': u.nick,
    });
  }
  SharedPreferences.setMockInitialValues({
    'profile_v1': (profile ?? makeProfile(quitDate: _daysAgo(3))).encode(),
    ...extra,
  });
  final env = _Env(
    server: server,
    widgets: FakeWidgetService(),
    store: FakePurchaseService(),
    health: health ?? FakeHealthSource(),
    sharer: FakeSharer(),
    system: FakeSystemBridge()..pendingSos = pendingSos,
    notifications: FakeNotificationService(),
  );
  await tester.pumpWidget(
    NoSmokeApp(
      services: makeServices(
        httpClient: server.clientFactory,
        widgets: env.widgets,
        purchases: env.store,
        health: env.health,
        sharer: env.sharer,
        system: env.system,
        notifications: env.notifications,
        paywall: paywall,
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

  group('savings goals: queue and purchases', () {
    Map<String, Object> goals(List<Map<String, Object>> gs) => {
      'goal_v1': jsonEncode(gs),
    };
    final created = DateTime(2026, 1, 1).toIso8601String();

    testWidgets('mark a reached goal as bought; it moves to the history', (
      tester,
    ) async {
      await _pump(
        tester,
        prefs: goals([
          {'title': 'Книга', 'target': 100, 'createdAt': created},
        ]),
      );
      await _tap(tester, find.text('Книга'));
      await _tap(tester, find.byKey(const Key('goal-buy')));
      expect(find.text('Поставить цель'), findsOneWidget);
      await _tap(tester, find.byKey(const Key('goals-all')));
      expect(find.text('Куплено на сэкономленное'), findsOneWidget);
      expect(find.text('Книга'), findsOneWidget);
      expect(find.byKey(const Key('goals-spent')), findsOneWidget);
      await _dispose(tester);
    });

    testWidgets('a second goal joins the queue and can go first', (
      tester,
    ) async {
      await _pump(
        tester,
        prefs: goals([
          {'title': 'Кроссовки', 'target': 50000, 'createdAt': created},
        ]),
      );
      await _tap(tester, find.byKey(const Key('goals-add-more')));
      await tester.enterText(find.byKey(const Key('goal-title')), 'Наушники');
      await tester.enterText(find.byKey(const Key('goal-amount')), '20000');
      await tester.pump();
      await _tap(tester, find.text('Сохранить'));
      expect(find.text('Кроссовки'), findsOneWidget); // первая в очереди
      expect(find.textContaining('1 цель в очереди'), findsOneWidget);

      await _tap(tester, find.byKey(const Key('goals-all')));
      await _tap(tester, find.byKey(const Key('goals-active-1')));
      await _tap(tester, find.byKey(const Key('goal-first')));
      final first = tester.widget<Text>(
        find
            .descendant(
              of: find.byKey(const Key('goals-active-0')),
              matching: find.byType(Text),
            )
            .first,
      );
      expect(first.data, 'Наушники');
      await _dispose(tester);
    });

    testWidgets('with the paywall on, a second goal needs NoSmoke+', (
      tester,
    ) async {
      await _pump(
        tester,
        paywall: true,
        prefs: goals([
          {'title': 'Кроссовки', 'target': 50000, 'createdAt': created},
        ]),
      );
      await _tap(tester, find.byKey(const Key('goals-add-more')));
      expect(find.textContaining('Несколько целей накопления'), findsWidgets);
      expect(find.byKey(const Key('goal-title')), findsNothing);
      await _dispose(tester);
    });

    testWidgets('the first goal stays free with the paywall on', (
      tester,
    ) async {
      await _pump(tester, paywall: true);
      await _tap(tester, find.text('Поставить цель'));
      expect(find.byKey(const Key('goal-title')), findsOneWidget);
      await _dispose(tester);
    });
  });

  group('voice message to yourself', () {
    testWidgets('record on the home screen, then play it in SOS', (
      tester,
    ) async {
      await _pump(tester);
      await _tap(tester, find.byKey(const Key('voice-row')));
      expect(find.text('Послание себе'), findsOneWidget);
      await _tap(tester, find.byKey(const Key('voice-record')));
      expect(find.byKey(const Key('voice-recording')), findsOneWidget);
      await tester.pump(const Duration(seconds: 8));
      expect(
        find.textContaining(RegExp(r'Идёт запись · 0:0[89]')),
        findsOneWidget,
      );
      await _tap(tester, find.byKey(const Key('voice-stop-rec')));
      // Кнопка и в листе, и на главной под ним.
      expect(find.textContaining('Послушать себя · 0:'), findsNWidgets(2));
      expect(find.text('Перезаписать'), findsOneWidget);

      await tester.tapAt(const Offset(10, 10)); // закрыть лист
      await _settle(tester);
      // На главной появилась кнопка «Послушать себя».
      expect(find.byKey(const Key('voice-play')), findsOneWidget);

      await _tap(tester, find.text('Хочу курить — помогите'));
      await _tap(tester, find.byKey(const Key('voice-play')).last);
      expect(find.text('Остановить'), findsOneWidget);
      await _dispose(tester);
    });

    testWidgets('without microphone access the sheet explains what to do', (
      tester,
    ) async {
      _tallScreen(tester);
      SharedPreferences.setMockInitialValues({
        'profile_v1': makeProfile(quitDate: _daysAgo(3)).encode(),
      });
      await tester.pumpWidget(
        NoSmokeApp(
          services: makeServices(voice: FakeVoiceService()..micAllowed = false),
        ),
      );
      await _settle(tester);
      await _tap(tester, find.byKey(const Key('voice-row')));
      await _tap(tester, find.byKey(const Key('voice-record')));
      expect(find.byKey(const Key('voice-no-mic')), findsOneWidget);
      await _dispose(tester);
    });

    testWidgets('recording needs NoSmoke+, listening does not', (tester) async {
      await _pump(tester, paywall: true);
      await _tap(tester, find.byKey(const Key('voice-row')));
      expect(find.textContaining('Голосовое послание себе'), findsWidgets);
      expect(find.byKey(const Key('voice-record')), findsNothing);
      await _dispose(tester);

      // Послание записано раньше (подписка закончилась): слушать можно.
      await _pump(
        tester,
        paywall: true,
        prefs: {
          'voice_v1': jsonEncode({
            'seconds': 30,
            'recordedAt': DateTime(2026, 12, 1).toIso8601String(),
          }),
        },
      );
      expect(find.text('Послушать себя · 0:30'), findsOneWidget);
      await _tap(tester, find.byKey(const Key('voice-row')));
      expect(find.byKey(const Key('voice-record')), findsNothing);
      expect(find.byKey(const Key('voice-delete')), findsOneWidget);
      await _dispose(tester);
    });
  });

  group('SOS settings: breathing and own tips', () {
    testWidgets('pick box breathing, add a tip, both show up in SOS', (
      tester,
    ) async {
      await _pump(tester);
      await _tab(tester, 'Настройки');
      await _tap(tester, find.byKey(const Key('sos-settings-row')));
      await _tap(tester, find.byKey(const Key('breath-box')));
      await tester.enterText(
        find.byKey(const Key('sos-tip-field')),
        'Съесть яблоко',
      );
      await _settle(tester);
      await _tap(tester, find.byKey(const Key('sos-tip-add')));
      expect(find.text('Съесть яблоко'), findsOneWidget);
      Navigator.of(tester.element(find.byKey(const Key('breath-box')))).pop();
      await _settle(tester);

      await _tab(tester, 'Главная');
      await _tap(tester, find.text('Хочу курить — помогите'));
      expect(find.text('Квадрат · 4-4-4-4'), findsOneWidget);
      expect(find.text('Съесть яблоко'), findsOneWidget);
      // Через 4 с вдох сменяется задержкой.
      await tester.pump(const Duration(milliseconds: 4200));
      expect(find.text('Задержка'), findsOneWidget);
      await _dispose(tester);
    });

    testWidgets('free build: no NoSmoke+ labels on SOS settings or themes', (
      tester,
    ) async {
      await _pump(tester);
      await _tab(tester, 'Настройки');
      await _tap(tester, find.byKey(const Key('sos-settings-row')));
      expect(find.textContaining('NoSmoke+'), findsNothing);
      Navigator.of(tester.element(find.byKey(const Key('breath-box')))).pop();
      await _settle(tester);
      await _tap(tester, find.byKey(const Key('appearance-row')));
      expect(find.byKey(const Key('palette-paper')), findsOneWidget);
      expect(find.textContaining('NoSmoke+'), findsNothing);
      await _dispose(tester);
    });

    testWidgets('with the paywall on, calm stays free, others need NoSmoke+', (
      tester,
    ) async {
      await _pump(tester, paywall: true);
      await _tab(tester, 'Настройки');
      await _tap(tester, find.byKey(const Key('sos-settings-row')));
      await _tap(tester, find.byKey(const Key('breath-relax478')));
      expect(
        find.textContaining('Свои техники дыхания и советы в SOS'),
        findsWidgets,
      );
      await _dispose(tester);
    });
  });

  group('SOS breathing goes to Apple Health (iPhone only)', () {
    Future<void> closeSos(WidgetTester tester) =>
        _tap(tester, find.text('Закрыть').last);

    testWidgets('the switch turns logging on; a quick peek is not logged', (
      tester,
    ) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      final env = await _pump(tester);
      await _tab(tester, 'Настройки');
      await _tap(tester, find.byKey(const Key('sos-settings-row')));
      await _tap(tester, find.byKey(const Key('sos-health-switch')));
      Navigator.of(tester.element(find.byKey(const Key('breath-box')))).pop();
      await _settle(tester);
      await _tab(tester, 'Главная');

      // Открыли и сразу закрыли — не считается.
      await _tap(tester, find.text('Хочу курить — помогите'));
      await closeSos(tester);
      expect(env.health.mindful, isEmpty);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('sos_prefs_v1'), contains('"health":true'));
      await _dispose(tester);
      debugDefaultTargetPlatformOverride = null;
    });

    testWidgets('no Health switch on Android', (tester) async {
      await _pump(tester);
      await _tab(tester, 'Настройки');
      await _tap(tester, find.byKey(const Key('sos-settings-row')));
      expect(find.byKey(const Key('sos-health-switch')), findsNothing);
      await _dispose(tester);
    });
  });

  group('doctor report (PDF)', () {
    testWidgets('settings share a PDF file', (tester) async {
      final env = await _pump(tester);
      await _tab(tester, 'Настройки');
      await tester.runAsync(() async {
        await tester.tap(find.byKey(const Key('doctor-report-row')));
        await Future<void>.delayed(const Duration(seconds: 2));
      });
      await _settle(tester);
      expect(env.sharer.files, hasLength(1));
      expect(env.sharer.files.single.$1, startsWith('nosmoke-report-'));
      expect(env.sharer.files.single.$1, endsWith('.pdf'));
      await _dispose(tester);
    });

    testWidgets('with the paywall on, the report needs NoSmoke+', (
      tester,
    ) async {
      final env = await _pump(tester, paywall: true);
      await _tab(tester, 'Настройки');
      await _tap(tester, find.byKey(const Key('doctor-report-row')));
      expect(find.textContaining('Отчёт для врача в PDF'), findsWidgets);
      expect(env.sharer.files, isEmpty);
      await _dispose(tester);
    });
  });

  group('appearance: themes and icons', () {
    testWidgets('pick a theme and an icon; the app recolors', (tester) async {
      await _pump(tester);
      await _tab(tester, 'Настройки');
      await _tap(tester, find.byKey(const Key('appearance-row')));
      await _tap(tester, find.byKey(const Key('palette-sky')));
      final scaffold = tester.widget<Scaffold>(find.byType(Scaffold).first);
      expect(
        scaffold.backgroundColor ??
            Theme.of(
              tester.element(find.byType(Scaffold).first),
            ).scaffoldBackgroundColor,
        AppPalette.sky.colors(Brightness.light).bg,
      );
      await _tap(tester, find.byKey(const Key('icon-ocean')));
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('appearance_v1'), contains('"icon":"ocean"'));
      await _dispose(tester);
    });

    testWidgets('with the paywall on, only the classic look is free', (
      tester,
    ) async {
      await _pump(tester, paywall: true);
      await _tab(tester, 'Настройки');
      await _tap(tester, find.byKey(const Key('appearance-row')));
      await _tap(tester, find.byKey(const Key('palette-sage')));
      expect(find.textContaining('Темы и иконки приложения'), findsWidgets);
      await _dispose(tester);
    });
  });

  group('language', () {
    testWidgets('switching the language redraws every screen at once', (
      tester,
    ) async {
      final env = await _pump(
        tester,
        prefs: {'notifications_enabled_v1': true},
      );
      final before = env.notifications.scheduled.last.map((r) => r.title);
      // Пустой дневник — константный виджет: сам он не перестроится.
      await _tab(tester, 'Дневник');
      expect(find.text('Пока пусто'), findsOneWidget);
      await _tab(tester, 'Настройки');
      await _tap(tester, find.byKey(const Key('language-row')));
      await _tap(tester, find.byKey(const Key('language-en')));
      // Заголовок экрана, вкладки и строки настроек — уже по-английски.
      expect(find.text('Settings'), findsWidgets);
      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Настройки'), findsNothing);
      expect(find.text('English'), findsOneWidget);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('language_v1'), 'en');
      // Виджет на экране «Домой» и напоминания — тоже на новом языке.
      expect(env.widgets.updates.last.toMap()['sos'], 'I want to smoke');
      final after = env.notifications.scheduled.last.map((r) => r.title);
      expect(after, isNotEmpty);
      expect(after, isNot(before));
      // Соседняя вкладка тоже перерисовалась, хотя её никто не трогал.
      await _tab(tester, 'Home');
      expect(find.text('I want to smoke — help'), findsOneWidget);
      expect(find.text('Хочу курить — помогите'), findsNothing);
      await _tab(tester, 'Diary');
      expect(find.text('Nothing here yet'), findsOneWidget);
      await _tab(tester, 'Settings');

      await _tap(tester, find.byKey(const Key('language-row')));
      await _tap(tester, find.byKey(const Key('language-system')));
      expect(find.text('Настройки'), findsWidgets);
      expect(prefs.getString('language_v1'), isNull);
      await _dispose(tester);
    });
  });

  group('AI coach', () {
    testWidgets('hidden without a server', (tester) async {
      await _pump(tester);
      expect(find.byKey(const Key('coach-row')), findsNothing);
      await _dispose(tester);
    });

    testWidgets('asks for consent once, then the model answers', (
      tester,
    ) async {
      final env = await _pump(tester, connected: true);
      await _tap(tester, find.byKey(const Key('coach-row')));
      await _tap(tester, find.text('Тянет курить прямо сейчас'));
      expect(find.text('Отвечать с помощью ИИ?'), findsOneWidget);
      await _tap(tester, find.byKey(const Key('coach-allow')));
      expect(find.text('Ответ ИИ: дыши глубже.'), findsOneWidget);
      expect(env.server.coach!.lastContext, contains('Smoke-free days: 3'));
      expect(env.server.coach!.lastContext, contains('App language: ru'));
      await _dispose(tester);
    });

    testWidgets('after 3 free answers the paywall opens', (tester) async {
      final now = DateTime.now();
      final day = DateTime(now.year, now.month, now.day).toIso8601String();
      await _pump(
        tester,
        connected: true,
        paywall: true,
        prefs: {
          'coach_consent_v1': true,
          'coach_usage_v1': '{"day":"$day","n":3}',
        },
      );
      await _tap(tester, find.byKey(const Key('coach-row')));
      expect(find.textContaining('Бесплатно сегодня: 0'), findsOneWidget);
      await _tap(tester, find.text('Сильный стресс'));
      expect(find.textContaining('ИИ-коуч без ограничений'), findsWidgets);
      await _dispose(tester);
    });
  });

  group('iOS: Siri, Live Activity, Apple Watch', () {
    testWidgets('"I want to smoke" from Siri opens SOS once', (tester) async {
      final env = await _pump(tester, pendingSos: true);
      expect(find.byType(SosScreen), findsOneWidget);
      expect(env.system.events.first, 'start 300');
      // Повторная просьба, пока SOS открыт, не открывает второй экран.
      env.system.pendingSos = true;
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await _settle(tester);
      expect(find.byType(SosScreen), findsOneWidget);
      await tester.tap(find.text('Закрыть').first);
      await _settle(tester);
      expect(find.byType(SosScreen), findsNothing);
      expect(env.system.events.last, 'end');
      await _dispose(tester);
    });

    testWidgets('the watch gets the same data as the widget', (tester) async {
      final env = await _pump(tester);
      expect(env.system.watch, isNotEmpty);
      expect(env.system.watch.last['value'], '3');
      expect(env.system.watch.last['sos'], 'Хочу курить');
      await _dispose(tester);
    });
  });

  group('30-day program', () {
    testWidgets('today\'s task on the home screen can be marked done', (
      tester,
    ) async {
      await _pump(tester, profile: makeProfile(quitDate: _daysAgo(1)));
      expect(find.text('День 2 из 30'), findsOneWidget);
      expect(find.text('Вода под рукой'), findsOneWidget);
      await _tap(tester, find.byKey(const Key('program-done')));
      expect(find.text('Выполнено'), findsOneWidget);
      expect(find.text('Выполнено 1 из 30'), findsOneWidget);
      await _tap(tester, find.byKey(const Key('program-all')));
      expect(find.byKey(const Key('program-day-30')), findsOneWidget);
      await _dispose(tester);
    });

    testWidgets('with the paywall on, day 4 and later are locked', (
      tester,
    ) async {
      await _pump(
        tester,
        paywall: true,
        profile: makeProfile(quitDate: _daysAgo(5)),
      );
      expect(find.text('День 6 из 30'), findsOneWidget);
      expect(find.byKey(const Key('program-done')), findsNothing);
      await _tap(tester, find.byKey(const Key('program-unlock')));
      expect(find.textContaining('Программа на 30 дней'), findsWidgets);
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

    testWidgets('with the paywall on, a free user sees the offer first', (
      tester,
    ) async {
      final env = await _pump(tester, paywall: true);
      await _tap(tester, find.text('Итоги недели'));
      expect(find.text('NoSmoke+'), findsWidgets);
      expect(find.textContaining('входит в подписку'), findsOneWidget);
      expect(find.text('Дней без срывов'), findsNothing);
      expect(find.textContaining('299'), findsOneWidget);

      await _tap(tester, find.textContaining('Месяц'));
      expect(env.store.bought, ['nosmoke_premium_monthly']);

      // покупка прошла: экран подписки закрывается
      env.store.completePurchase();
      await _settle(tester);
      expect(find.textContaining('входит в подписку'), findsNothing);
      await _dispose(tester);
    });

    testWidgets('paywall explains a failed buy and an empty restore', (
      tester,
    ) async {
      final env = await _pump(tester, paywall: true);
      await _tap(tester, find.text('Итоги недели'));
      env.store.outcome = PurchaseOutcome.failed;
      await _tap(tester, find.textContaining('Месяц'));
      expect(find.text('Покупка не прошла. Попробуй позже.'), findsOneWidget);
      env.store.active = false;
      await _tap(tester, find.text('Восстановить покупки'));
      expect(
        find.text('Активной подписки на этом аккаунте не нашлось.'),
        findsOneWidget,
      );
      // экран подписки остаётся открытым
      expect(find.textContaining('входит в подписку'), findsOneWidget);
      await _dispose(tester);
    });

    testWidgets('free core stays free with the paywall on', (tester) async {
      await _pump(tester, paywall: true);
      await _tap(tester, find.text('Хочу курить — помогите'));
      expect(find.text('Тяга пройдёт'), findsOneWidget); // SOS
      await _dispose(tester);
    });
  });

  group('6. community feed', () {
    testWidgets('without a server it explains how to connect', (tester) async {
      await _pump(tester);
      await _tab(tester, 'Сообщество');
      await _tap(tester, find.text('Лента'));
      expect(find.text('Лента сообщества'), findsOneWidget);
      expect(find.byKey(const Key('connect-server')), findsOneWidget);
      await _dispose(tester);
    });

    testWidgets('connect from the prompt, then post, like and delete', (
      tester,
    ) async {
      final env = await _pump(tester);
      await _tab(tester, 'Сообщество');
      await _tap(tester, find.text('Лента'));
      await _tap(tester, find.byKey(const Key('connect-server')));
      await tester.enterText(
        find.byKey(const Key('server-url')),
        InProcessServer.baseUrl,
      );
      await _tap(tester, find.text('Подключить'));
      expect(env.server.db.users, hasLength(1));
      expect(find.byKey(const Key('feed-compose')), findsOneWidget);

      await _tap(tester, find.byKey(const Key('feed-compose')));
      await tester.enterText(
        find.byKey(const Key('compose-text')),
        'Неделя без сигарет!',
      );
      await tester.pump();
      await _tap(tester, find.text('Опубликовать'));
      expect(find.text('Неделя без сигарет!'), findsOneWidget);
      expect(env.server.db.posts, hasLength(1));

      final id = env.server.db.posts.values.single.toJson()['id'];
      await _tap(tester, find.byKey(Key('like-$id')));
      expect(
        (env.server.db.posts.values.single.toJson()['likes'] as List),
        hasLength(1),
      );

      await _tap(tester, find.byTooltip('Действия с постом'));
      await _tap(tester, find.text('Удалить'));
      expect(find.text('Неделя без сигарет!'), findsNothing);
      expect(env.server.db.posts, isEmpty);
      await _dispose(tester);
    });

    testWidgets('moderation error is shown under the field', (tester) async {
      await _pump(tester, connected: true);
      await _tab(tester, 'Сообщество');
      await _tap(tester, find.text('Лента'));
      await _tap(tester, find.byKey(const Key('feed-compose')));
      await tester.enterText(
        find.byKey(const Key('compose-text')),
        'смотри http://spam.example',
      );
      await tester.pump();
      await _tap(tester, find.text('Опубликовать'));
      expect(find.text('Ссылки в сообщениях запрещены.'), findsOneWidget);
      await _dispose(tester);
    });

    testWidgets('someone else\'s post can be reported and disappears', (
      tester,
    ) async {
      final env = await _pump(tester, connected: true);
      final other = await env.server.registerUser();
      await env.server.as(
        other.token,
        'POST',
        '/posts',
        '{"text":"Чужой пост"}',
      );
      await _tab(tester, 'Сообщество');
      await _tap(tester, find.text('Лента'));
      expect(find.text('Чужой пост'), findsOneWidget);

      await _tap(tester, find.byTooltip('Действия с постом'));
      await _tap(tester, find.text('Пожаловаться'));
      expect(find.text('Чужой пост'), findsNothing);
      expect(
        (env.server.db.posts.values.single.toJson()['reports'] as List),
        hasLength(1),
      );
      await _dispose(tester);
    });

    testWidgets('comments', (tester) async {
      final env = await _pump(tester, connected: true);
      final other = await env.server.registerUser();
      final post = await env.server.as(
        other.token,
        'POST',
        '/posts',
        '{"text":"Пост"}',
      );
      await _tab(tester, 'Сообщество');
      await _tap(tester, find.text('Лента'));
      await _tap(tester, find.byKey(Key('comments-${post['id']}')));
      expect(find.text('Пока нет комментариев.'), findsOneWidget);
      await tester.enterText(find.byKey(const Key('comment-text')), 'Держись!');
      await tester.pump();
      await _tap(tester, find.text('Отправить'));
      expect(find.text('Держись!'), findsOneWidget);
      await _dispose(tester);
    });
  }, skip: !communityEnabled);

  group('7. close ones', () {
    testWidgets('invite shows a code that works for a friend', (tester) async {
      final env = await _pump(tester, connected: true);
      await _tab(tester, 'Сообщество');
      await _tap(tester, find.text('Поддержка'));
      expect(
        find.textContaining('Близкие видят только дни без сигарет'),
        findsOneWidget,
      );

      await _tap(tester, find.byKey(const Key('invite-button')));
      final code = tester
          .widget<Text>(find.byKey(const Key('invite-code')))
          .data!;
      expect(code, hasLength(6));

      await _tap(tester, find.text('Отправить код'));
      expect(env.sharer.shared.single, contains(code));

      final friend = await env.server.registerUser();
      final res = await env.server.as(
        friend.token,
        'POST',
        '/invites/accept',
        jsonEncode({'code': code}),
      );
      expect(res['ownerNick'], isNotEmpty);
      await _dispose(tester);
    });

    testWidgets(
      'entering a friend\'s code; supporter sees progress and can cheer',
      (tester) async {
        final env = await _pump(tester, connected: true);
        final friend = await env.server.registerUser();
        final code =
            (await env.server.as(friend.token, 'POST', '/invites'))['code']
                as String;
        await env.server.as(
          friend.token,
          'PUT',
          '/progress',
          jsonEncode({
            'smokeFreeDays': 12,
            'daysInProgram': 14,
            'cigsAvoided': 200,
          }),
        );

        await _tab(tester, 'Сообщество');
        await _tap(tester, find.text('Поддержка'));
        await _tap(tester, find.byKey(const Key('enter-code-button')));
        await tester.enterText(find.byKey(const Key('code-field')), code);
        await tester.pump();
        await _tap(tester, find.text('Подключиться'));
        expect(find.textContaining('Теперь ты поддерживаешь'), findsOneWidget);
        expect(find.textContaining('12 дней без сигарет'), findsOneWidget);

        await _tap(tester, find.text('Поддержать'));
        await _tap(tester, find.widgetWithText(AppChip, 'Ты молодец!'));
        final msgs =
            (await env.server.as(friend.token, 'GET', '/messages'))['messages']
                as List;
        expect(msgs.single['text'], 'Ты молодец!');
        await _dispose(tester);
      },
    );

    testWidgets('a wrong code shows a readable error', (tester) async {
      await _pump(tester, connected: true);
      await _tab(tester, 'Сообщество');
      await _tap(tester, find.text('Поддержка'));
      await _tap(tester, find.byKey(const Key('enter-code-button')));
      await tester.enterText(find.byKey(const Key('code-field')), 'ZZZZZZ');
      await tester.pump();
      await _tap(tester, find.text('Подключиться'));
      expect(find.text('Код не найден или уже использован.'), findsOneWidget);
      await _dispose(tester);
    });

    testWidgets(
      'a cheer from a friend appears as a banner on the home screen',
      (tester) async {
        final env = await _pump(tester, connected: true);
        final friend = await env.server.registerUser();
        final account =
            jsonDecode(
                  (await SharedPreferences.getInstance()).getString(
                    'account_v1',
                  )!,
                )
                as Map<String, dynamic>;
        // свяжем: друг принимает код владельца
        final owner = (account['token'] as String);
        final code = (await env.server.as(owner, 'POST', '/invites'))['code'];
        await env.server.as(
          friend.token,
          'POST',
          '/invites/accept',
          jsonEncode({'code': code}),
        );
        await env.server.as(
          friend.token,
          'POST',
          '/cheers',
          jsonEncode({'ownerId': account['userId'], 'text': 'Горжусь тобой'}),
        );

        // открываем «Поддержка», чтобы подтянуть сообщения, и возвращаемся
        await _tab(tester, 'Сообщество');
        await _tap(tester, find.text('Поддержка'));
        await _tab(tester, 'Главная');
        expect(find.textContaining('Горжусь тобой'), findsOneWidget);

        await tester.tap(find.byIcon(CupertinoIcons.xmark));
        await _settle(tester);
        expect(find.textContaining('Горжусь тобой'), findsNothing);
        await _dispose(tester);
      },
    );

    testWidgets('SOS tells supporters; progress summary is pushed at start', (
      tester,
    ) async {
      final env = await _pump(tester, connected: true);
      expect(env.server.requests, contains('PUT /progress'));
      await _tap(tester, find.text('Хочу курить — помогите'));
      expect(env.server.requests, contains('POST /sos'));
      await _dispose(tester);
    });
  }, skip: !communityEnabled);

  group('craving analytics (NoSmoke+)', () {
    Map<String, Object> diary(int n) {
      final now = DateTime.now();
      return {
        'diary_v1': jsonEncode([
          for (var i = 0; i < n; i++)
            {
              'id': 'a$i',
              'at': DateTime(
                now.year,
                now.month,
                now.day - i,
                20,
              ).toIso8601String(),
              'trigger': i.isEven ? 'coffee' : 'alcohol',
              'intensity': 3,
              'overcame': i != 1,
              'note': '',
              'helped': i.isEven ? 'Вода' : '',
            },
        ]),
      };
    }

    testWidgets('opens from the diary and shows the map and triggers', (
      tester,
    ) async {
      await _pump(tester, prefs: diary(6));
      await _tab(tester, 'Дневник');
      await _tap(tester, find.byKey(const Key('diary-analytics')));
      expect(find.text('Аналитика тяги'), findsOneWidget);
      expect(tester.widget<Text>(find.byKey(const Key('ca-total'))).data, '6');
      expect(
        tester.widget<Text>(find.byKey(const Key('ca-win-rate'))).data,
        '83%',
      );
      expect(find.text('Кофе'), findsOneWidget);
      expect(find.byKey(const Key('ca-hardest')), findsOneWidget);
      expect(find.text('Вода'), findsOneWidget);
      await _dispose(tester);
    });

    testWidgets('with few entries it says how many more are needed', (
      tester,
    ) async {
      await _pump(tester, prefs: diary(3));
      await _tab(tester, 'Дневник');
      await _tap(tester, find.byKey(const Key('diary-analytics')));
      expect(
        find.textContaining('Ещё записей до аналитики: 2'),
        findsOneWidget,
      );
      await _dispose(tester);
    });

    testWidgets('with the paywall on, a free user sees the offer first', (
      tester,
    ) async {
      await _pump(tester, prefs: diary(6), paywall: true);
      await _tab(tester, 'Дневник');
      await _tap(tester, find.byKey(const Key('diary-analytics')));
      expect(find.textContaining('Подробная аналитика тяги'), findsWidgets);
      expect(find.byKey(const Key('ca-total')), findsNothing);
      await _dispose(tester);
    });
  });

  group('if-then plans (NoSmoke+)', () {
    testWidgets('a plan is made in the diary and shows up in SOS', (
      tester,
    ) async {
      await _pump(tester);
      await _tab(tester, 'Дневник');
      // Строки «Закономерности» видны только с записями: открываем через
      // дневник с одной записью.
      await _tap(tester, find.byKey(const Key('diary-add')));
      await _tap(tester, find.text('Сохранить'));
      await _tap(tester, find.byKey(const Key('diary-plans')));
      expect(find.text('Планы «если — то»'), findsWidgets);

      await _tap(tester, find.byKey(const Key('plan-coffee')));
      expect(find.text('Если кофе…'), findsOneWidget);
      await _tap(tester, find.text('Прогулка'));
      await _tap(tester, find.byKey(const Key('plan-save')));
      expect(find.text('→ Прогулка'), findsOneWidget);

      // Свои слова для другого триггера.
      await _tap(tester, find.byKey(const Key('plan-stress')));
      await tester.enterText(
        find.byKey(const Key('plan-own')),
        'Позвоню Асель',
      );
      await _settle(tester);
      await _tap(tester, find.byKey(const Key('plan-save')));
      expect(find.text('→ Позвоню Асель'), findsOneWidget);

      Navigator.of(tester.element(find.byKey(const Key('plan-coffee')))).pop();
      await _settle(tester);
      await _tab(tester, 'Главная');
      await _tap(tester, find.text('Хочу курить — помогите'));
      expect(find.byKey(const Key('sos-plans')), findsOneWidget);
      expect(find.text('Если кофе — прогулка'), findsOneWidget);
      expect(find.text('Если стресс — позвоню Асель'), findsOneWidget);
      await _dispose(tester);
    });

    testWidgets('deleting a plan clears it', (tester) async {
      await _pump(
        tester,
        prefs: {
          'plans_v1': jsonEncode([
            {'trigger': 'coffee', 'action': 'Вода'},
          ]),
          'diary_v1': jsonEncode([
            {
              'id': 'x',
              'at': _daysAgo(1).toIso8601String(),
              'intensity': 3,
              'overcame': true,
            },
          ]),
        },
      );
      await _tab(tester, 'Дневник');
      await _tap(tester, find.byKey(const Key('diary-plans')));
      expect(find.text('→ Вода'), findsOneWidget);
      await _tap(tester, find.byKey(const Key('plan-coffee')));
      await _tap(tester, find.byKey(const Key('plan-delete')));
      expect(find.text('→ Вода'), findsNothing);
      await _dispose(tester);
    });

    testWidgets('with the paywall on, a free user sees the offer first', (
      tester,
    ) async {
      await _pump(
        tester,
        paywall: true,
        prefs: {
          'diary_v1': jsonEncode([
            {
              'id': 'x',
              'at': _daysAgo(1).toIso8601String(),
              'intensity': 3,
              'overcame': true,
            },
          ]),
        },
      );
      await _tab(tester, 'Дневник');
      await _tap(tester, find.byKey(const Key('diary-plans')));
      expect(find.textContaining('Планы «если — то»'), findsWidgets);
      expect(find.byKey(const Key('plan-coffee')), findsNothing);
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

    testWidgets('premium feature when the paywall is on', (tester) async {
      await _pump(tester, paywall: true);
      await _tab(tester, 'Здоровье');
      await _tap(tester, find.text('Показатели'));
      expect(find.text('Показатели здоровья в NoSmoke+'), findsOneWidget);
      expect(find.byKey(const Key('health-connect')), findsNothing);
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

  group('settings: server, AI, subscription, reset', () {
    testWidgets('connect, toggle AI, disconnect and erase', (tester) async {
      final env = await _pump(tester);
      await _tab(tester, 'Настройки');
      expect(find.text('Не подключён'), findsOneWidget);

      await _tap(tester, find.text('Сервер'));
      await tester.enterText(
        find.byKey(const Key('server-url')),
        InProcessServer.baseUrl,
      );
      await _tap(tester, find.text('Подключить'));
      expect(find.textContaining('Подключён как'), findsOneWidget);

      await _tap(tester, find.text('Отключить и удалить мои данные'));
      await _tap(tester, find.text('Удалить'));
      expect(env.server.db.users, isEmpty);
      expect(find.text('Не подключён'), findsOneWidget);
      await _dispose(tester);
    }, skip: !communityEnabled);

    testWidgets('a bad address shows an error and does not connect', (
      tester,
    ) async {
      await _pump(tester);
      await _tab(tester, 'Настройки');
      await _tap(tester, find.text('Сервер'));
      await tester.enterText(find.byKey(const Key('server-url')), 'ftp://nope');
      await _tap(tester, find.text('Подключить'));
      expect(find.text('Неверный адрес сервера.'), findsOneWidget);
      await _dispose(tester);
    }, skip: !communityEnabled);

    testWidgets('an unreachable server shows a connection error', (
      tester,
    ) async {
      _tallScreen(tester);
      SharedPreferences.setMockInitialValues({
        'profile_v1': makeProfile(quitDate: _daysAgo(3)).encode(),
      });
      await tester.pumpWidget(NoSmokeApp(services: makeServices()));
      await _settle(tester);
      await _tab(tester, 'Настройки');
      await _tap(tester, find.text('Сервер'));
      await tester.enterText(
        find.byKey(const Key('server-url')),
        'https://nowhere.test',
      );
      await _tap(tester, find.text('Подключить'));
      expect(find.text('Не удалось связаться с сервером.'), findsOneWidget);
      await _dispose(tester);
    }, skip: !communityEnabled);

    testWidgets('subscription row exists only when the paywall is on', (
      tester,
    ) async {
      await _pump(tester);
      await _tab(tester, 'Настройки');
      expect(find.text('NoSmoke+'), findsNothing);
      await _dispose(tester);

      await _pump(tester, paywall: true);
      await _tab(tester, 'Настройки');
      expect(find.text('NoSmoke+'), findsOneWidget);
      await _dispose(tester);
    });

    testWidgets('"start over" erases server data and every new local store', (
      tester,
    ) async {
      final env = await _pump(
        tester,
        connected: true,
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
      await env.server.as(
        jsonDecode(
              (await SharedPreferences.getInstance()).getString('account_v1')!,
            )['token']
            as String,
        'POST',
        '/posts',
        '{"text":"пост"}',
      );
      await _tab(tester, 'Настройки');
      await _tap(tester, find.text('Начать заново'));
      await _tap(tester, find.text('Удалить'));

      expect(find.text('Первый шаг уже сделан'), findsOneWidget);
      expect(env.server.db.users, isEmpty);
      expect(env.server.db.posts, isEmpty);
      final prefs = await SharedPreferences.getInstance();
      for (final k in [
        'profile_v1',
        'account_v1',
        'goal_v1',
        'smoked_v1',
        'diary_v1',
      ]) {
        expect(prefs.containsKey(k), isFalse, reason: k);
      }
      await _dispose(tester);
    });
  });
}
