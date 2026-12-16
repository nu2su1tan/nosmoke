import 'dart:typed_data';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'dart:async';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:nosmoke/features/appearance/data/app_icon_service.dart';
import 'package:nosmoke/features/voice/data/voice_service.dart';
import 'package:nosmoke/app/session.dart';
import 'package:nosmoke/features/health_data/data/health_source.dart';
import 'package:nosmoke/features/health_data/domain/health_metrics.dart';
import 'package:nosmoke/features/home_widget/data/widget_service.dart';
import 'package:nosmoke/features/home_widget/domain/widget_snapshot.dart';
import 'package:nosmoke/features/plan/data/purchase_service.dart';
import 'package:nosmoke/features/plan/domain/entitlements.dart';
import 'package:nosmoke/core/services/contact_picker.dart';
import 'package:nosmoke/core/services/phone_dialer.dart';
import 'package:nosmoke/core/services/analytics_service.dart';
import 'package:nosmoke/core/services/share_service.dart';
import 'package:nosmoke/core/services/system_bridge.dart';
import 'package:nosmoke/features/notifications/data/notification_service.dart';
import 'package:nosmoke/features/notifications/domain/reminder.dart';
import 'package:nosmoke/features/profile/domain/profile.dart';

class FakeNotificationService implements NotificationService {
  FakeNotificationService({this.grant = true, this.throwOnSchedule = false});

  bool grant;
  bool throwOnSchedule;

  /// Порядок вызовов: 'schedule' / 'cancel'.
  final List<String> events = [];
  int permissionRequests = 0;
  int cancelAllCalls = 0;
  final List<List<Reminder>> scheduled = [];

  @override
  Future<bool> requestPermission() async {
    permissionRequests++;
    return grant;
  }

  @override
  Future<void> schedule(List<Reminder> reminders) async {
    if (throwOnSchedule) throw StateError('schedule failed');
    events.add('schedule');
    scheduled.add(reminders);
  }

  @override
  Future<void> cancelAll() async {
    events.add('cancel');
    cancelAllCalls++;
  }
}

class FakeDialer implements PhoneDialer {
  FakeDialer({this.succeed = true});

  bool succeed;
  final List<String> calls = [];

  @override
  Future<bool> call(String phone) async {
    calls.add(phone);
    return succeed;
  }
}

class FakeContactPicker implements ContactPicker {
  FakeContactPicker([this.contact]);

  /// Что «выберет» человек; null — закроет окно.
  PickedContact? contact;
  int opened = 0;

  @override
  Future<PickedContact?> pickPhone() async {
    opened++;
    return contact;
  }
}

class FakeAnalytics implements AnalyticsService {
  FakeAnalytics({this.available = false});

  final List<String> events = [];
  bool _enabled = true;

  @override
  final bool available;

  @override
  bool get enabled => _enabled;

  @override
  Future<void> setEnabled(bool value) async => _enabled = value;

  @override
  void log(String event, [Map<String, Object> params = const {}]) =>
      events.add(params.isEmpty ? event : '$event $params');
}

class FakeSharer implements ShareService {
  final List<String> shared = [];

  final List<int> images = [];
  final List<String> imageCaptions = [];

  @override
  Future<void> shareText(String text) async => shared.add(text);

  final List<(String, Uint8List)> files = [];

  @override
  Future<void> shareFile(
    Uint8List bytes, {
    required String name,
    required String mimeType,
    String text = '',
  }) async => files.add((name, bytes));

  @override
  Future<void> shareImage(Uint8List png, {String text = ''}) async {
    images.add(png.length);
    imageCaptions.add(text);
  }
}

class FakeAppIconService implements AppIconService {
  FakeAppIconService({this.supported = true});

  @override
  bool supported;
  final List<AppIconChoice> changes = [];

  @override
  Future<bool> set(AppIconChoice icon) async {
    if (!supported) return false;
    changes.add(icon);
    return true;
  }
}

/// Запись «удаётся» без микрофона; [micAllowed] = false — доступа нет.
class FakeVoiceService implements VoiceService {
  bool micAllowed = true;
  bool hasFile = false;
  int plays = 0;
  final _done = StreamController<void>.broadcast();

  @override
  Future<bool> startRecording() async => micAllowed;

  @override
  Future<bool> stopRecording({required bool keep}) async {
    if (keep) hasFile = true;
    return keep;
  }

  @override
  Future<void> play() async => plays++;

  @override
  Future<void> stopPlaying() async {}

  /// Имитирует окончание воспроизведения.
  void finish() => _done.add(null);

  @override
  Stream<void> get playbackDone => _done.stream;

  @override
  Future<void> delete() async => hasFile = false;
}

class FakeSystemBridge implements SystemBridge {
  final List<String> events = [];
  final List<Map<String, String>> watch = [];

  /// Просьба открыть SOS из Siri; сбрасывается при чтении.
  bool pendingSos = false;

  @override
  Future<void> sosStarted({
    required String title,
    required String reason,
    required Duration left,
  }) async => events.add('start ${left.inSeconds}');

  @override
  Future<void> sosEnded() async => events.add('end');

  @override
  Future<bool> consumePendingSos() async {
    final p = pendingSos;
    pendingSos = false;
    return p;
  }

  @override
  Future<void> updateWatch(Map<String, String> data) async => watch.add(data);
}

class FakeWidgetService implements WidgetService {
  final List<WidgetSnapshot> updates = [];
  final StreamController<Uri?> clickController =
      StreamController<Uri?>.broadcast();
  Uri? launch;

  @override
  Future<void> update(WidgetSnapshot s) async => updates.add(s);

  @override
  Stream<Uri?> get clicks => clickController.stream;

  @override
  Future<Uri?> launchUri() async => launch;
}

class FakeHealthSource implements HealthSource {
  FakeHealthSource({this.access = HealthAccess.granted, this.days = const []});

  HealthAccess access;
  List<DailyHealth> days;
  int connectCalls = 0;

  @override
  Future<HealthAccess> connect() async {
    connectCalls++;
    return access;
  }

  @override
  Future<List<DailyHealth>> daily(DateTime from, DateTime to) async => days;

  bool mindfulAllowed = true;
  final List<Duration> mindful = [];

  @override
  Future<bool> allowMindfulWrite() async => mindfulAllowed;

  @override
  Future<bool> logMindful(DateTime start, DateTime end) async {
    mindful.add(end.difference(start));
    return true;
  }
}

class FakePurchaseService implements PurchaseService {
  @override
  Future<String?> appUserId() async => null;

  final StreamController<bool> _premium = StreamController<bool>.broadcast();
  final List<String> bought = [];
  int restores = 0;
  List<PremiumProduct> available = const [
    PremiumProduct(
      id: 'nosmoke_premium_monthly',
      title: 'Месяц',
      price: '299 ₸',
    ),
    PremiumProduct(id: 'nosmoke_premium_yearly', title: 'Год', price: '1990 ₸'),
  ];

  /// Что вернёт магазин на вопрос о статусе (null — нет сети).
  bool? active;

  /// Чем закончится следующая покупка.
  PurchaseOutcome outcome = PurchaseOutcome.purchased;

  /// Имитирует успешную покупку (событие от магазина).
  void completePurchase() {
    active = true;
    _premium.add(true);
  }

  /// Имитирует окончание или отмену подписки.
  void expire() {
    active = false;
    _premium.add(false);
  }

  @override
  Stream<bool> get premiumChanges => _premium.stream;

  @override
  Future<bool?> status() async => active;

  @override
  Future<List<PremiumProduct>> products() async => available;

  @override
  Future<PurchaseOutcome> buy(String productId) async {
    bought.add(productId);
    if (outcome == PurchaseOutcome.purchased) active = true;
    return outcome;
  }

  @override
  Future<bool?> restore() async {
    restores++;
    return active;
  }

  @override
  void dispose() => _premium.close();
}

/// HTTP-клиент, который никуда не ходит: любой запрос — «нет связи».
http.Client offlineClient() =>
    MockClient((_) async => throw http.ClientException('offline'));

Services makeServices({
  FakeNotificationService? notifications,
  FakeDialer? dialer,
  FakeContactPicker? contacts,
  FakeSharer? sharer,
  FakeAnalytics? analytics,
  FakePurchaseService? purchases,
  FakeHealthSource? health,
  FakeWidgetService? widgets,
  FakeVoiceService? voice,
  FakeAppIconService? appIcon,
  FakeSystemBridge? system,
  http.Client Function()? httpClient,
  bool paywall = false,
}) => Services(
  notifications: notifications ?? FakeNotificationService(),
  dialer: dialer ?? FakeDialer(),
  contacts: contacts ?? FakeContactPicker(),
  sharer: sharer ?? FakeSharer(),
  analytics: analytics ?? FakeAnalytics(),
  purchases: purchases ?? FakePurchaseService(),
  health: health ?? FakeHealthSource(),
  widgets: widgets ?? FakeWidgetService(),
  voice: voice ?? FakeVoiceService(),
  appIcon: appIcon ?? FakeAppIconService(),
  system: system ?? FakeSystemBridge(),
  httpClient: httpClient ?? offlineClient,
  paywall: paywall,
);

Profile makeProfile({
  int cigs = 20,
  QuitMode mode = QuitMode.cold,
  int years = 5,
  DateTime? quitDate,
  String motivationText = 'дочь',
  Set<Trigger> triggers = const {Trigger.coffee},
  String currency = '₸',
}) => Profile(
  cigsPerDay: cigs,
  packPrice: 2000,
  cigsPerPack: 20,
  yearsSmoking: years,
  triggers: triggers,
  motivations: const {Motivation.health},
  motivationText: motivationText,
  quitMode: mode,
  quitDate: quitDate ?? DateTime(2026, 1, 1),
  currency: currency,
);

/// Тесты проверяют русские тексты, поэтому язык устройства фиксируем как «ru».
void useRussianLocale() {
  final b = TestWidgetsFlutterBinding.ensureInitialized();
  b.platformDispatcher.localesTestValue = const [Locale('ru')];
  b.platformDispatcher.localeTestValue = const Locale('ru');
}

/// Открывает выбор валюты кнопкой в поле цены и выбирает валюту по коду
/// («RUB») или, если передан [custom], вводит свою.
Future<void> pickCurrency(
  WidgetTester tester, {
  String? code,
  String? custom,
}) async {
  final button = find.byKey(const Key('currency-button')).first;
  await tester.ensureVisible(button);
  await tester.pumpAndSettle();
  await tester.tap(button);
  await tester.pumpAndSettle();
  if (custom != null) {
    await tester.enterText(find.byKey(const Key('currency-search')), custom);
    await tester.pump();
    await tester.tap(find.byKey(const Key('currency-custom')));
  } else {
    final row = find.byKey(Key('currency-$code')).first;
    await tester.ensureVisible(row);
    await tester.pumpAndSettle();
    await tester.tap(row);
  }
  await tester.pumpAndSettle();
}
