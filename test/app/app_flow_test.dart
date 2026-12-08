import 'package:flutter/cupertino.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nosmoke/app/app.dart';
import 'package:nosmoke/app/features.dart';
import 'package:nosmoke/core/services/contact_picker.dart';
import 'package:nosmoke/core/ui/app_button.dart';
import 'package:nosmoke/core/ui/app_chip.dart';
import 'package:nosmoke/features/sos/presentation/sos_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/fakes.dart';

/// Высокий экран, чтобы все элементы помещались без прокрутки.
/// Вкладка с челленджами: без сообщества она называется «Челленджи».
final _challengesTab = communityEnabled ? 'Сообщество' : 'Награды';

void _tallScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(900, 2600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

class _Env {
  _Env(this.notifications, this.dialer, this.sharer);

  final FakeNotificationService notifications;
  final FakeDialer dialer;
  final FakeSharer sharer;
}

Future<_Env> _pumpHome(
  WidgetTester tester, {
  bool grant = true,
  bool dialSucceeds = true,
  Map<String, Object> extraPrefs = const {},
  FakeContactPicker? contacts,
}) async {
  _tallScreen(tester);
  final today = DateTime.now();
  final profile = makeProfile(
    quitDate: DateTime(today.year, today.month, today.day - 3),
  );
  SharedPreferences.setMockInitialValues({
    'profile_v1': profile.encode(),
    ...extraPrefs,
  });
  final env = _Env(
    FakeNotificationService(grant: grant),
    FakeDialer(succeed: dialSucceeds),
    FakeSharer(),
  );
  await tester.pumpWidget(
    NoSmokeApp(
      services: makeServices(
        notifications: env.notifications,
        dialer: env.dialer,
        contacts: contacts,
        sharer: env.sharer,
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 100));
  await tester.pump(const Duration(milliseconds: 100));
  return env;
}

Future<void> _openTab(WidgetTester tester, String label) async {
  await tester.tap(
    find.descendant(
      of: find.byType(CupertinoTabBar),
      matching: find.text(label),
    ),
  );
  await tester.pump(const Duration(milliseconds: 300));
}

/// Два кадра: первый запускает анимацию, второй её завершает.
Future<void> _settle(WidgetTester tester) async {
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pump(const Duration(milliseconds: 500));
}

Future<void> _dispose(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
}

void main() {
  useRussianLocale();
  testWidgets('onboarding: currency is required, then home shows it', (
    tester,
  ) async {
    _tallScreen(tester);
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(NoSmokeApp(services: makeServices()));
    await tester.pumpAndSettle();

    expect(find.text('Первый шаг уже сделан'), findsOneWidget);
    await tester.tap(find.byType(AppButton)); // начать
    await tester.pumpAndSettle();
    await tester.tap(find.byType(AppButton)); // сигареты
    await tester.pumpAndSettle();

    // Шаг «цена»: без валюты дальше нельзя.
    expect(find.text('Сколько стоит пачка?'), findsOneWidget);
    expect(tester.widget<AppButton>(find.byType(AppButton)).onPressed, isNull);
    // Неактивная кнопка объясняет, чего не хватает.
    expect(find.byKey(const Key('continue-hint')), findsOneWidget);
    await pickCurrency(tester, code: 'RUB');
    expect(
      tester.widget<AppButton>(find.byType(AppButton)).onPressed,
      isNotNull,
    );
    expect(find.byKey(const Key('continue-hint')), findsNothing);
    await tester.tap(find.byType(AppButton));
    await tester.pumpAndSettle();

    // почему, когда тянет, способ
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.byType(AppButton));
      await tester.pumpAndSettle();
    }
    expect(find.text('Твой план готов'), findsOneWidget);
    expect(find.textContaining('₽'), findsWidgets);

    await tester.tap(find.byType(AppButton));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Без сигарет'), findsOneWidget);
    await _dispose(tester);
  });

  testWidgets('onboarding: custom currency', (tester) async {
    _tallScreen(tester);
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(NoSmokeApp(services: makeServices()));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(AppButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(AppButton));
    await tester.pumpAndSettle();

    expect(tester.widget<AppButton>(find.byType(AppButton)).onPressed, isNull);
    await pickCurrency(tester, custom: 'тг');
    expect(find.text('тг'), findsOneWidget); // в кнопке валюты
    expect(
      tester.widget<AppButton>(find.byType(AppButton)).onPressed,
      isNotNull,
    );
    await _dispose(tester);
  });

  testWidgets('home shows progress stats', (tester) async {
    await _pumpHome(tester);
    expect(find.text('Без сигарет'), findsOneWidget);
    expect(find.text('Сэкономлено'), findsOneWidget);
    expect(find.textContaining('₸'), findsWidgets); // валюта пользователя
    expect(find.text('Не выкурено'), findsOneWidget);
    expect(find.textContaining('День программы: 4'), findsOneWidget);
    expect(find.textContaining('Следующая веха'), findsOneWidget);
    await _dispose(tester);
  });

  testWidgets('SOS: timer counts down and overcame is logged to the diary', (
    tester,
  ) async {
    await _pumpHome(tester);
    await tester.tap(find.text('Хочу курить — помогите'));
    await _settle(tester);

    expect(find.text('Тяга пройдёт'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(SosScreen),
        matching: find.text('«дочь»'),
      ),
      findsOneWidget,
    );
    expect(find.byKey(const Key('sos-timer')), findsOneWidget);

    await tester.pump(const Duration(seconds: 3));
    final timer = tester.widget<Text>(find.byKey(const Key('sos-timer')));
    expect(timer.data, anyOf(contains('04:57'), contains('04:56')));
    // Кнопки итога видны сразу, без прокрутки.
    expect(find.text('Тяга прошла').hitTestable(), findsOneWidget);
    expect(find.text('Не удалось удержаться').hitTestable(), findsOneWidget);

    // Опрос о триггере — уже после тяги, а не во время неё.
    expect(find.widgetWithText(AppChip, 'Кофе'), findsNothing);
    await tester.tap(find.text('Тяга прошла'));
    await _settle(tester);
    expect(find.text('Тяга позади'), findsOneWidget);
    await tester.tap(find.widgetWithText(AppChip, 'Кофе'));
    await tester.pump();
    await tester.tap(find.text('Сохранить'));
    await _settle(tester);
    expect(find.text('Молодец! Ещё одна тяга позади.'), findsOneWidget);

    await _openTab(tester, 'Дневник');
    expect(find.text('Кофе'), findsOneWidget);
    await _dispose(tester);
  });

  testWidgets('SOS: relapse path opens the relapse sheet', (tester) async {
    await _pumpHome(tester);
    await tester.tap(find.text('Хочу курить — помогите'));
    await _settle(tester);
    await tester.tap(find.text('Не удалось удержаться'));
    await _settle(tester);
    expect(find.text('Бывает. Это не конец'), findsOneWidget);
    await _dispose(tester);
  });

  testWidgets('relapse keeps the program progress and shows support', (
    tester,
  ) async {
    await _pumpHome(tester);
    // Срыв записывается из SOS: на главной отдельной кнопки нет.
    expect(find.text('Случился срыв'), findsNothing);
    await tester.tap(find.text('Хочу курить — помогите'));
    await _settle(tester);
    await tester.tap(find.text('Не удалось удержаться'));
    await _settle(tester);
    expect(find.text('Бывает. Это не конец'), findsOneWidget);

    await tester.tap(find.text('Записать и продолжить'));
    await _settle(tester);

    expect(find.textContaining('Это часть пути'), findsOneWidget);
    expect(find.textContaining('День программы: 4'), findsOneWidget);
    // Срыв сегодня не отнимает прошедшие дни без сигарет.
    final hero = tester.widget<Text>(find.byKey(const Key('smoked-count')));
    expect(hero.data, '3');
    expect(find.textContaining('Текущая серия: 0 ч'), findsOneWidget);
    await _dispose(tester);
  });

  testWidgets('diary: add an entry manually', (tester) async {
    await _pumpHome(tester);
    await _openTab(tester, 'Дневник');
    expect(find.textContaining('Записей пока нет'), findsOneWidget);

    await tester.tap(find.byKey(const Key('diary-add')));
    await _settle(tester);
    await tester.tap(find.widgetWithText(AppChip, 'Стресс'));
    await tester.pump();
    await tester.tap(find.text('Сохранить'));
    await _settle(tester);

    expect(find.text('Стресс'), findsOneWidget);
    expect(find.textContaining('Записей пока нет'), findsNothing);
    await _dispose(tester);
  });

  testWidgets('health timeline, achievements on the rewards tab', (
    tester,
  ) async {
    await _pumpHome(tester);
    await _openTab(tester, 'Здоровье');
    expect(find.text('20 минут'), findsOneWidget);
    expect(find.text('24 часа'), findsOneWidget);
    expect(find.text('Достижения'), findsNothing);
    expect(find.byKey(const Key('milestone-done')), findsWidgets);
    expect(find.textContaining('Пройдено'), findsWidgets);

    await _openTab(tester, _challengesTab);
    expect(
      find.byKey(const Key('achievement-streak_3-unlocked')),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('achievement-streak_7-locked')),
      findsOneWidget,
    );
    await _dispose(tester);
  });

  testWidgets(
    'settings: enabling reminders requests permission and schedules',
    (tester) async {
      final env = await _pumpHome(tester);
      final fake = env.notifications;
      await _openTab(tester, 'Настройки');
      await tester.tap(find.byType(CupertinoSwitch).first);
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 300));

      expect(fake.permissionRequests, 1);
      expect(fake.scheduled, isNotEmpty);
      expect(fake.scheduled.last.length, greaterThanOrEqualTo(2));
      expect(
        tester
            .widget<CupertinoSwitch>(find.byType(CupertinoSwitch).first)
            .value,
        isTrue,
      );

      await tester.tap(find.byType(CupertinoSwitch).first);
      await tester.pump(const Duration(milliseconds: 300));
      expect(fake.cancelAllCalls, 1);
      await _dispose(tester);
    },
  );

  testWidgets('settings: denied permission keeps reminders off', (
    tester,
  ) async {
    final env = await _pumpHome(tester, grant: false);
    final fake = env.notifications;
    await _openTab(tester, 'Настройки');
    await tester.tap(find.byType(CupertinoSwitch).first);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));

    expect(
      tester.widget<CupertinoSwitch>(find.byType(CupertinoSwitch).first).value,
      isFalse,
    );
    expect(fake.scheduled, isEmpty);
    expect(find.textContaining('Нет разрешения'), findsOneWidget);
    await _dispose(tester);
  });

  testWidgets('settings: plan is editable without starting over', (
    tester,
  ) async {
    await _pumpHome(tester);
    await _openTab(tester, 'Настройки');
    await tester.tap(find.text('Цена пачки'));
    await _settle(tester);
    await tester.enterText(find.byKey(const Key('price-field')), '3000');
    await tester.pump();
    await tester.tap(find.text('Сохранить'));
    await _settle(tester);
    await _settle(tester);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('profile_v1'), contains('"packPrice":3000.0'));
    expect(prefs.getString('profile_v1'), contains('"motivationText":"дочь"'));
    expect(find.textContaining('3\u00A0000'), findsOneWidget);
    await _dispose(tester);
  });

  testWidgets('settings: reset wipes data and returns to onboarding', (
    tester,
  ) async {
    final env = await _pumpHome(tester);
    final fake = env.notifications;
    await _openTab(tester, 'Настройки');
    await tester.tap(find.text('Начать заново'));
    await _settle(tester);
    await tester.tap(find.text('Удалить'));
    await _settle(tester);

    expect(find.text('Первый шаг уже сделан'), findsOneWidget);
    expect(fake.cancelAllCalls, greaterThanOrEqualTo(1));
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('profile_v1'), isNull);
    await _dispose(tester);
  });

  testWidgets('SOS: call a friend asks for a contact first, then dials', (
    tester,
  ) async {
    final env = await _pumpHome(tester);
    await tester.tap(find.text('Хочу курить — помогите'));
    await _settle(tester);

    await tester.ensureVisible(find.text('Позвонить другу'));
    await tester.tap(find.text('Позвонить другу'));
    await _settle(tester);
    expect(find.text('Кому звонить в трудную минуту?'), findsOneWidget);

    // Некорректный номер не принимается.
    await tester.enterText(find.byKey(const Key('friend-phone')), '12');
    await tester.tap(find.text('Сохранить'));
    await tester.pump();
    expect(find.text('Введи корректный номер'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('friend-name')), 'Айдос');
    await tester.enterText(
      find.byKey(const Key('friend-phone')),
      '+7 (777) 123-45-67',
    );
    await tester.tap(find.text('Сохранить'));
    await _settle(tester);

    expect(env.dialer.calls, ['+77771234567']);
    expect(find.text('Позвонить: Айдос'), findsOneWidget);

    // Второй раз звоним сразу, без диалога.
    await tester.tap(find.text('Позвонить: Айдос'));
    await _settle(tester);
    expect(env.dialer.calls, hasLength(2));
    await _dispose(tester);
  });

  testWidgets('SOS: the friend can be picked from contacts', (tester) async {
    final contacts = FakeContactPicker(
      const PickedContact(name: 'Мама', phone: '+7 (701) 555-12-34'),
    );
    final env = await _pumpHome(tester, contacts: contacts);
    await tester.tap(find.text('Хочу курить — помогите'));
    await _settle(tester);
    await tester.ensureVisible(find.text('Позвонить другу'));
    await tester.tap(find.text('Позвонить другу'));
    await _settle(tester);

    await tester.tap(find.text('Выбрать из контактов'));
    await tester.pump();
    expect(contacts.opened, 1);
    expect(find.text('Мама'), findsOneWidget);
    expect(find.text('+7 (701) 555-12-34'), findsOneWidget);

    await tester.tap(find.text('Сохранить'));
    await _settle(tester);
    expect(env.dialer.calls, ['+77015551234']);
    expect(find.text('Позвонить: Мама'), findsOneWidget);
    await _dispose(tester);
  });

  testWidgets('settings: a typed name stays when picking from contacts', (
    tester,
  ) async {
    final contacts = FakeContactPicker();
    await _pumpHome(tester, contacts: contacts);
    await _openTab(tester, 'Настройки');
    await tester.ensureVisible(find.text('Не задан'));
    await tester.tap(find.text('Не задан'));
    await _settle(tester);

    await tester.enterText(find.byKey(const Key('friend-name')), 'Брат');
    // Окно контактов закрыли без выбора — поля не меняются.
    await tester.tap(find.text('Выбрать из контактов'));
    await tester.pump();
    expect(find.text('Брат'), findsOneWidget);

    contacts.contact = const PickedContact(
      name: 'Ерлан Сапаров',
      phone: '+77019998877',
    );
    await tester.tap(find.text('Выбрать из контактов'));
    await tester.pump();
    expect(find.text('Брат'), findsOneWidget);
    expect(find.text('Ерлан Сапаров'), findsNothing);

    await tester.tap(find.text('Сохранить'));
    await _settle(tester);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('friend_name_v1'), 'Брат');
    expect(prefs.getString('friend_phone_v1'), '+77019998877');
    await _dispose(tester);
  });

  testWidgets('SOS: shows an error when the phone cannot be opened', (
    tester,
  ) async {
    await _pumpHome(
      tester,
      dialSucceeds: false,
      extraPrefs: {
        'friend_name_v1': 'Аружан',
        'friend_phone_v1': '+77001112233',
      },
    );
    await tester.tap(find.text('Хочу курить — помогите'));
    await _settle(tester);
    await tester.ensureVisible(find.text('Позвонить: Аружан'));
    await tester.tap(find.text('Позвонить: Аружан'));
    await _settle(tester);
    expect(find.text('Не удалось открыть телефон'), findsOneWidget);
    await _dispose(tester);
  });

  testWidgets('settings: friend can be edited and removed', (tester) async {
    await _pumpHome(
      tester,
      extraPrefs: {
        'friend_name_v1': 'Аружан',
        'friend_phone_v1': '+77001112233',
      },
    );
    await _openTab(tester, 'Настройки');
    expect(find.textContaining('Аружан'), findsOneWidget);
    await tester.tap(find.byTooltip('Удалить контакт'));
    await tester.pump();
    expect(find.text('Не задан'), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('friend_phone_v1'), isNull);
    await _dispose(tester);
  });

  testWidgets('settings: user can change the currency', (tester) async {
    await _pumpHome(tester);
    await _openTab(tester, 'Главная');
    expect(find.textContaining('₸'), findsWidgets);

    await _openTab(tester, 'Настройки');
    await tester.tap(find.text('Валюта'));
    await _settle(tester);
    await tester.enterText(find.byKey(const Key('currency-search')), 'кирг');
    await tester.pump();
    expect(find.text('Киргизский сом'), findsOneWidget);
    await tester.tap(find.byKey(const Key('currency-KGS')));
    await _settle(tester);
    await _settle(tester);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('profile_v1'), contains('"currency":"сом"'));
    await _openTab(tester, 'Главная');
    expect(find.textContaining('сом'), findsWidgets);
    expect(find.textContaining('₸'), findsNothing);
    await _dispose(tester);
  });

  testWidgets('community: join a challenge, then leave', (tester) async {
    await _pumpHome(tester);
    await _openTab(tester, _challengesTab);
    // Серии без срывов — это достижения, челленджами они не дублируются.
    expect(find.text('Неделя без срывов'), findsNothing);
    await tester.ensureVisible(find.text('10 побед над тягой'));

    await tester.tap(find.text('Принять вызов').first);
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.textContaining('из 10 раз'), findsOneWidget);
    expect(find.text('Выйти'), findsOneWidget);

    await tester.tap(find.text('Выйти'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.textContaining('из 10 раз'), findsNothing);
    await _dispose(tester);
  });

  testWidgets('community: cravings challenge progresses from the diary', (
    tester,
  ) async {
    await _pumpHome(tester);
    await _openTab(tester, _challengesTab);
    // «10 побед над тягой» — первый челлендж.
    await tester.ensureVisible(find.text('10 побед над тягой'));
    await tester.tap(find.text('Принять вызов').first);
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('0 из 10 раз'), findsOneWidget);

    await _openTab(tester, 'Главная');
    await tester.tap(find.text('Хочу курить — помогите'));
    await _settle(tester);
    await tester.tap(find.text('Тяга прошла'));
    await _settle(tester);
    await tester.tap(find.text('Пропустить'));
    await _settle(tester);

    await _openTab(tester, _challengesTab);
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('1 из 10 раз'), findsOneWidget);
    await _dispose(tester);
  });

  testWidgets('community: share progress and tips', (tester) async {
    final env = await _pumpHome(tester);
    await _openTab(tester, _challengesTab);
    await tester.tap(find.text('Поддержка'));
    await _settle(tester);

    expect(find.text('Тяга проходит сама'), findsOneWidget);
    await tester.tap(find.text('Поделиться прогрессом'));
    await tester.pump();
    expect(env.sharer.shared, hasLength(1));
    expect(env.sharer.shared.single, contains('Я не курю уже 3 дня'));
    expect(env.sharer.shared.single, contains('₸'));
    await _dispose(tester);
  }, skip: !communityEnabled);
}
