import 'package:flutter/foundation.dart';

import '../../../l10n/tr.dart';

/// Платная подписка включается только при сборке с флагом:
/// flutter build ... --dart-define=PAYWALL=true
/// Пока магазины не настроены, всё доступно бесплатно.
const paywallEnabled = bool.fromEnvironment('PAYWALL');

/// Что входит в подписку. Первой идёт самая ценная: в таком порядке
/// функции показаны в пейволе. SOS, счётчик, дневник, срывы, челленджи и
/// напоминания всегда бесплатны.
enum PremiumFeature {
  cravingAnalytics,
  copingPlans,
  savingsGoals,
  voiceMessage,
  sosCustom,
  doctorReport,
  appearance,
  program,
  weeklyReport,
  widgets,
  healthMetrics;

  String get title => switch (this) {
    PremiumFeature.cravingAnalytics => tr.pfCraving,
    PremiumFeature.copingPlans => tr.pfPlans,
    PremiumFeature.savingsGoals => tr.pfGoals,
    PremiumFeature.voiceMessage => tr.pfVoice,
    PremiumFeature.sosCustom => tr.pfSos,
    PremiumFeature.doctorReport => tr.pfDoctor,
    PremiumFeature.appearance => tr.pfAppearance,
    PremiumFeature.program => tr.pfProgram,
    PremiumFeature.weeklyReport => tr.pfWeekly,
    PremiumFeature.widgets => tr.pfWidgets,
    PremiumFeature.healthMetrics => tr.pfHealth,
  };

  /// Есть ли функция на текущей платформе. Виджет домашнего экрана пока
  /// только на Android: на iOS нет Widget Extension, продавать его нельзя.
  bool get isAvailable => switch (this) {
    PremiumFeature.widgets => defaultTargetPlatform == TargetPlatform.android,
    _ => true,
  };

  /// Функции подписки, доступные на текущей платформе (для пейвола).
  static List<PremiumFeature> get available =>
      values.where((f) => f.isAvailable).toList();
}

class PremiumProduct {
  const PremiumProduct({
    required this.id,
    required this.title,
    required this.price,
  });

  final String id;
  final String title;
  final String price;
}

const premiumProductIds = {'nosmoke_premium_monthly', 'nosmoke_premium_yearly'};
