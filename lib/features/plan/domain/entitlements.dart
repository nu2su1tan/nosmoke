import '../../../l10n/tr.dart';

/// Платная подписка включается только при сборке с флагом:
/// flutter build ... --dart-define=PAYWALL=true
/// Пока магазины не настроены, всё доступно бесплатно.
const paywallEnabled = bool.fromEnvironment('PAYWALL');

/// Что входит в подписку. SOS, счётчик, дневник, срывы, челленджи и
/// напоминания всегда бесплатны.
enum PremiumFeature {
  weeklyReport,
  widgets,
  healthMetrics;

  String get title => switch (this) {
    PremiumFeature.weeklyReport => tr.pfWeekly,
    PremiumFeature.widgets => tr.pfWidgets,
    PremiumFeature.healthMetrics => tr.pfHealth,
  };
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
