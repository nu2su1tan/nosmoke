import '../../../core/utils/formatters.dart';
import '../../profile/domain/profile.dart';

/// Длина программы и сколько дней доступно без подписки.
const programLength = 30;
const programFreeDays = 3;

/// День программы (1..∞) по дате старта; 0 — программа ещё не началась.
int programDay(Profile p, DateTime now) {
  final d = daysBetween(p.quitDate, now);
  return d < 0 ? 0 : d + 1;
}

/// Доступен ли [day]: наступил и (бесплатный или есть подписка).
bool programDayOpen(int day, int today, {required bool premium}) =>
    day <= today && (day <= programFreeDays || premium);
