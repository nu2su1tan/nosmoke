import '../features/profile/domain/profile.dart';
import 'app_localizations.dart';

extension TriggerL10n on Trigger {
  String text(AppL10n l) => switch (this) {
    Trigger.coffee => l.trigCoffee,
    Trigger.stress => l.trigStress,
    Trigger.alcohol => l.trigAlcohol,
    Trigger.afterMeal => l.trigAfterMeal,
    Trigger.workBreak => l.trigWorkBreak,
    Trigger.company => l.trigCompany,
    Trigger.boredom => l.trigBoredom,
  };
}

extension MotivationL10n on Motivation {
  String text(AppL10n l) => switch (this) {
    Motivation.health => l.motHealth,
    Motivation.family => l.motFamily,
    Motivation.money => l.motMoney,
    Motivation.sport => l.motSport,
    Motivation.pregnancy => l.motPregnancy,
    Motivation.freedom => l.motFreedom,
  };
}
