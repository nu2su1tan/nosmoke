import '../../diary/domain/diary_insights.dart';
import '../../profile/domain/profile.dart';
import '../../progress/domain/progress.dart';

/// Сколько сообщений в день коуч отвечает без подписки.
const freeCoachPerDay = 3;

/// Где коуч не показывается. Он работает на бесплатном тарифе Gemini API:
/// по условиям Google его нельзя предлагать в ЕЭЗ, Швейцарии и
/// Великобритании, а России нет в списке стран Gemini API.
const coachBlockedRegions = {
  'AT', 'BE', 'BG', 'HR', 'CY', 'CZ', 'DK', 'EE', 'FI', 'FR', 'DE', 'GR', //
  'HU', 'IE', 'IT', 'LV', 'LT', 'LU', 'MT', 'NL', 'PL', 'PT', 'RO', 'SK', //
  'SI', 'ES', 'SE', 'IS', 'LI', 'NO', 'CH', 'GB', 'RU',
};

/// Доступен ли коуч в стране устройства ([country] — код ISO, «KZ»).
bool coachAvailableIn(String? country) =>
    country == null || !coachBlockedRegions.contains(country.toUpperCase());

enum CoachRole { user, assistant }

class CoachMessage {
  const CoachMessage(this.role, this.text, {this.error = false});

  final CoachRole role;
  final String text;

  /// Ответ не пришёл: показываем подсказку вместо ответа модели.
  final bool error;
}

final _crisis = RegExp(
  r'(суицид|самоубий|покончить с собой|убить себя|не хочу жить|навредить себе|'
  r'причинить себе вред|suicid|kill myself|end my life|want to die|'
  r"don't want to live|hurt myself|self-harm|өзімді өлтір|"
  r'өмір сүргім келмейді|өзіме зиян)',
  caseSensitive: false,
);

/// Сообщения о кризисе обрабатываются на телефоне, без модели и без сети.
bool isCrisisMessage(String text) => _crisis.hasMatch(text);

/// Сводка для модели: только то, что человек сам ввёл, без имени,
/// контактов и точных дат.
String coachContext(
  Profile p,
  ProgressSnapshot s,
  DiaryInsights i, {
  required String lang,
}) => [
  'App language: $lang',
  'Smoke-free days: ${s.streakActive ? s.smokeFree.inDays : 0} '
      '(days in program: ${s.daysInProgram})',
  'Slips: ${s.relapseCount}',
  'Used to smoke: ${p.cigsPerDay} a day for ${p.yearsSmoking} years',
  p.quitMode == QuitMode.gradual
      ? 'Mode: gradual reduction'
      : 'Mode: cold turkey',
  if (p.motivationText.isNotEmpty) 'Reason to quit: ${p.motivationText}',
  if (i.topTrigger != null) 'Main trigger: ${i.topTrigger!.name}',
  if (i.peakHour != null) 'Cravings peak around ${i.peakHour}:00',
  if (i.topHelper != null) 'What helped most: ${i.topHelper}',
].join('\n');
