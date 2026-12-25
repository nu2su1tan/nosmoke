import '../core/services/phone_dialer.dart';
import '../core/services/analytics_service.dart';
import '../core/services/share_service.dart';
import '../features/challenges/data/challenge_store.dart';
import '../features/challenges/presentation/challenge_controller.dart';
import '../features/diary/data/diary_store.dart';
import '../features/diary/presentation/diary_controller.dart';
import '../features/goals/data/goal_store.dart';
import '../features/goals/presentation/goal_controller.dart';
import '../features/health_data/data/health_source.dart';
import '../features/health_data/presentation/health_controller.dart';
import '../features/home_widget/data/widget_service.dart';
import '../features/notifications/data/notification_service.dart';
import '../features/notifications/data/reminder_scheduler.dart';
import '../features/profile/domain/profile.dart';
import '../features/progress/domain/progress.dart';
import '../features/relapse/data/relapse_store.dart';
import '../features/relapse/presentation/relapse_controller.dart';
import '../features/settings/data/settings_store.dart';
import '../features/settings/presentation/settings_controller.dart';
import '../features/smoked/data/smoked_store.dart';
import '../features/smoked/presentation/smoked_controller.dart';
import 'live_sync.dart';

/// Внешние сервисы приложения; в тестах подменяются заглушками.
class Services {
  Services({
    required this.notifications,
    this.dialer = const UrlLauncherDialer(),
    this.sharer = const SharePlusService(),
    this.analytics = const NoAnalytics(),
    HealthSource? health,
    WidgetService? widgets,
  }) : health = health ?? PlatformHealthSource(),
       widgets = widgets ?? HomeWidgetService();

  final NotificationService notifications;
  final PhoneDialer dialer;
  final ShareService sharer;
  final AnalyticsService analytics;
  final HealthSource health;
  final WidgetService widgets;
}

/// Всё состояние, которое существует, пока профиль создан.
class Session {
  Session._({
    required this.profile,
    required this.diary,
    required this.relapses,
    required this.smoked,
    required this.goals,
    required this.settings,
    required this.challenges,
    required this.healthData,
    required this.scheduler,
    required this.liveSync,
    required this.services,
  });

  final Profile profile;
  final DiaryController diary;
  final RelapseController relapses;
  final SmokedController smoked;
  final GoalController goals;
  final SettingsController settings;
  final ChallengeController challenges;
  final HealthController healthData;
  final ReminderScheduler scheduler;
  final LiveSync liveSync;
  final Services services;

  bool _wiping = false;

  /// Идёт стирание данных: экраны не должны реагировать на пустеющие списки
  /// (например, показывать достижения).
  bool get isWiping => _wiping;

  static Future<Session> start(Profile profile, Services services) async {
    final diary = DiaryController(diaryStore());
    final relapses = RelapseController(relapseStore());
    final smoked = SmokedController(smokedStore());
    final goals = GoalController(goalStore());
    final settings = SettingsController(
      SettingsStore(),
      services.notifications,
    );
    final healthData = HealthController(services.health);
    await Future.wait([
      diary.load(),
      relapses.load(),
      smoked.load(),
      goals.load(),
      settings.load(),
      healthData.load(),
    ]);
    final challenges = ChallengeController(challengeStore(), diary, relapses);
    await challenges.load();

    final scheduler = ReminderScheduler(
      profile: profile,
      diary: diary,
      settings: settings,
      relapses: relapses,
      smoked: smoked,
      service: services.notifications,
    );
    final liveSync = LiveSync(
      profile: profile,
      relapses: relapses,
      smoked: smoked,
      widgets: services.widgets,
    );
    await scheduler.refresh();
    // Сеть не должна задерживать запуск: синхронизация идёт фоном.
    liveSync.sync();
    return Session._(
      profile: profile,
      diary: diary,
      relapses: relapses,
      smoked: smoked,
      goals: goals,
      settings: settings,
      challenges: challenges,
      healthData: healthData,
      scheduler: scheduler,
      liveSync: liveSync,
      services: services,
    );
  }

  /// Снимок прогресса «сейчас» с учётом записей «выкурил(а) по плану».
  ProgressSnapshot progressNow([DateTime? now]) => computeProgress(
    profile,
    relapses.items,
    now ?? DateTime.now(),
    smoked: smoked.items,
  );

  /// Стирает все пользовательские данные.
  Future<void> wipe() async {
    _wiping = true;
    // Сначала отписываем фоновые обновления, иначе очистка данных заново
    // запланирует напоминания и отправит сводку.
    scheduler.dispose();
    liveSync.dispose();
    await diary.clear();
    await relapses.clear();
    await smoked.clear();
    await goals.clear();
    await challenges.clear();
    await healthData.clear();
    await settings.clear();
    await services.notifications.cancelAll();
  }

  void dispose() {
    scheduler.dispose();
    liveSync.dispose();
    challenges.dispose();
    diary.dispose();
    relapses.dispose();
    smoked.dispose();
    goals.dispose();
    settings.dispose();
    healthData.dispose();
  }
}
