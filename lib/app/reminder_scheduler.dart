import 'package:flutter/foundation.dart';

import '../features/diary/presentation/diary_controller.dart';
import '../features/plan/domain/maintenance.dart';
import '../features/plans/presentation/plans_controller.dart';
import '../features/profile/domain/profile.dart';
import '../features/progress/domain/progress.dart';
import '../features/relapse/presentation/relapse_controller.dart';
import '../features/settings/presentation/settings_controller.dart';
import '../features/smoked/presentation/smoked_controller.dart';
import '../features/notifications/domain/reminder.dart';
import '../features/notifications/data/notification_service.dart';

/// Пересобирает расписание напоминаний при изменении дневника, срывов
/// или настроек. В режиме закрепления (90+ дней) напоминаний меньше.
class ReminderScheduler {
  ReminderScheduler({
    required this.profile,
    required this.diary,
    required this.settings,
    required this.relapses,
    required this.smoked,
    required this.service,
    this.plans,
  }) {
    diary.addListener(refresh);
    plans?.addListener(refresh);
    settings.addListener(refresh);
    relapses.addListener(refresh);
  }

  final Profile profile;
  final DiaryController diary;
  final SettingsController settings;
  final RelapseController relapses;
  final SmokedController smoked;
  final NotificationService service;
  final PlansController? plans;

  bool _disposed = false;

  List<Reminder> get currentPlan {
    final s = computeProgress(
      profile,
      relapses.items,
      DateTime.now(),
      smoked: smoked.items,
    );
    return planReminders(
      profile,
      diary.insights,
      maintenance: isMaintenance(s),
      plans: plans?.plans ?? const [],
    );
  }

  Future<void> refresh() async {
    if (_disposed || !settings.notificationsEnabled) return;
    try {
      await service.schedule(currentPlan);
    } catch (e) {
      // Сбой уведомлений не должен ломать приложение.
      debugPrint('Reminder scheduling failed: $e');
    }
  }

  void dispose() {
    if (_disposed) return;
    _disposed = true;
    diary.removeListener(refresh);
    plans?.removeListener(refresh);
    settings.removeListener(refresh);
    relapses.removeListener(refresh);
  }
}
