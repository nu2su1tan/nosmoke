// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppL10nRu extends AppL10n {
  AppL10nRu([String locale = 'ru']) : super(locale);

  @override
  String get appTitle => 'NoSmoke';

  @override
  String get tabHome => 'Главная';

  @override
  String get tabDiary => 'Дневник';

  @override
  String get tabHealth => 'Здоровье';

  @override
  String get tabCommunity => 'Сообщество';

  @override
  String get tabChallenges => 'Награды';

  @override
  String get tabSettings => 'Настройки';

  @override
  String get startupFailedTitle => 'Не удалось\nзагрузить данные';

  @override
  String get startupFailedBody => 'Твой прогресс не потерян.';

  @override
  String get retry => 'Повторить';

  @override
  String get onbWelcomeTitle => 'Первый шаг уже сделан';

  @override
  String get onbWelcomeBody =>
      'Ответь на несколько вопросов, и мы составим план именно для тебя. Это займёт пару минут.';

  @override
  String get onbStart => 'Начать';

  @override
  String get onbReady => 'Поехали';

  @override
  String get onbSkip => 'Пропустить';

  @override
  String get onbNext => 'Дальше';

  @override
  String get onbCigsTitle => 'Сколько сигарет в день ты куришь?';

  @override
  String get onbPerDay => 'в день';

  @override
  String get onbPriceTitle => 'Сколько стоит пачка?';

  @override
  String get onbPriceSubtitle =>
      'Так мы посчитаем, сколько денег ты сэкономишь.';

  @override
  String get onbPackPrice => 'Цена пачки';

  @override
  String get onbCigsPerPack => 'сигарет в пачке';

  @override
  String get onbYearsTitle => 'Сколько лет ты куришь?';

  @override
  String get onbYears => 'лет';

  @override
  String get onbTriggersTitle => 'Когда тянет сильнее всего?';

  @override
  String get onbTriggersSubtitle =>
      'Перед этими моментами пришлём поддержку. Выбери всё, что подходит.';

  @override
  String get onbMotivationTitle => 'Почему ты хочешь бросить?';

  @override
  String get onbMotivationSubtitle =>
      'Покажем это в трудную минуту. Своими словами работает сильнее.';

  @override
  String get onbOwnWords => 'Своими словами';

  @override
  String get onbOptional => 'Необязательно';

  @override
  String get onbModeTitle => 'Как будем бросать?';

  @override
  String get onbModeCold => 'Сразу';

  @override
  String get onbModeColdSub => 'С выбранной даты ни одной сигареты';

  @override
  String get onbModeGradual => 'Постепенно';

  @override
  String get onbModeGradualSub =>
      'Каждую неделю меньше, пока не дойдём до нуля';

  @override
  String get onbStartDate => 'Дата старта';

  @override
  String get onbDone => 'Готово';

  @override
  String get onbSummaryTitle => 'Твой план готов';

  @override
  String get onbSumStart => 'Старт';

  @override
  String get onbSumMode => 'Способ';

  @override
  String get onbSumByWeek => 'Лимит в день по неделям';

  @override
  String get onbSumMonth => 'Сэкономишь за месяц';

  @override
  String get onbSumYear => 'Сэкономишь за год';

  @override
  String get onbSumReason => 'Твоя причина';

  @override
  String get onbAdvice => 'Совет';

  @override
  String get onbDoctor =>
      'При таком стаже и количестве сигарет стоит обсудить с врачом никотинзаместительную терапию. Это повышает шансы на успех.';

  @override
  String get trigCoffee => 'Кофе';

  @override
  String get trigStress => 'Стресс';

  @override
  String get trigAlcohol => 'Алкоголь';

  @override
  String get trigAfterMeal => 'После еды';

  @override
  String get trigWorkBreak => 'Перерыв на работе';

  @override
  String get trigCompany => 'Компания';

  @override
  String get trigBoredom => 'Скука';

  @override
  String get motHealth => 'Здоровье';

  @override
  String get motFamily => 'Семья';

  @override
  String get motMoney => 'Деньги';

  @override
  String get motSport => 'Спорт';

  @override
  String get motPregnancy => 'Беременность';

  @override
  String get motFreedom => 'Свобода от зависимости';

  @override
  String get helperLink => 'Хочу помочь близкому бросить';

  @override
  String get helperTitle => 'Помочь бросить';

  @override
  String get helperIntro =>
      'Давление и чувство вины почти не работают. Работают факты, терпение и твоя поддержка. Начни с цифр: о них проще всего говорить спокойно.';

  @override
  String get helperCalcHeader => 'Сколько стоят сигареты';

  @override
  String get helperCigsPerDay => 'Сигарет в день';

  @override
  String get helperPackPrice => 'Цена пачки';

  @override
  String get helperPerMonth => 'В месяц';

  @override
  String get helperPerYear => 'В год';

  @override
  String get helperPerTenYears => 'За 10 лет';

  @override
  String get helperTalkHeader => 'Как говорить об этом';

  @override
  String get helperDo1 =>
      'Спроси, почему человек курит, и выслушай без осуждения.';

  @override
  String get helperDo2 => 'Говори, что он тебе дорог, а не что курить плохо.';

  @override
  String get helperDo3 =>
      'Предложи конкретную помощь: прогулка вместе, звонок в трудную минуту.';

  @override
  String get helperDo4 => 'Радуйся каждому дню без сигарет, даже одному.';

  @override
  String get helperDont1 =>
      'Не пилить, не стыдить, не пугать. От этого курят больше.';

  @override
  String get helperDont2 =>
      'Не считай срыв провалом. Большинству нужно несколько попыток.';

  @override
  String get helperDont3 => 'Не прятать сигареты и не ставить ультиматумов.';

  @override
  String get helperDoHeader => 'Что работает';

  @override
  String get helperDontHeader => 'Что не работает';

  @override
  String get helperShare => 'Отправить цифры';

  @override
  String get helperCardTitle => 'Карточка для близкого';

  @override
  String get helperCardCosts => 'Сигареты стоят';

  @override
  String get helperCardPerYear => 'в год';

  @override
  String get helperCardPerTenYears => 'за 10 лет';

  @override
  String get helperCardCta => 'Бросить можно. Вместе проще.';

  @override
  String get helperCardDownload => 'Скачай NoSmoke:';

  @override
  String helperShareText(String perYear, String perTenYears, String link) {
    return 'Смотри, что получается: курение стоит примерно $perYear в год и $perTenYears за 10 лет. Я не осуждаю. Просто мне важно твоё здоровье, и я помогу, чем смогу. Бросать помогает приложение NoSmoke: $link';
  }

  @override
  String get helperBack => 'Назад';

  @override
  String get onbRemindersTitle => 'Напоминания';

  @override
  String get onbRemindersBody =>
      'Утренняя мотивация, вечерний чек-ин и предупреждение перед самыми трудными часами. С ними легче не сорваться.';

  @override
  String cigsUnit(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'сигарет',
      many: 'сигарет',
      few: 'сигареты',
      one: 'сигарета',
    );
    return '$_temp0';
  }

  @override
  String daysUnit(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'дней',
      many: 'дней',
      few: 'дня',
      one: 'день',
    );
    return '$_temp0';
  }

  @override
  String durDays(int d, String hms) {
    return '$d д $hms';
  }

  @override
  String get agoJustNow => 'только что';

  @override
  String agoMinutes(int n) {
    return '$n мин назад';
  }

  @override
  String agoHours(int n) {
    return '$n ч назад';
  }

  @override
  String get agoYesterday => 'вчера';

  @override
  String get close => 'Закрыть';

  @override
  String get cancel => 'Отмена';

  @override
  String get undo => 'Отменить';

  @override
  String get save => 'Сохранить';

  @override
  String get delete => 'Удалить';

  @override
  String get done => 'Готово';

  @override
  String get yourReason => 'Твоя причина';

  @override
  String get support => 'Поддержка';

  @override
  String get progToday => 'Сегодня';

  @override
  String progMoreMessages(int n) {
    return 'И ещё сообщений: $n';
  }

  @override
  String get progMessageFromLoved => 'Сообщение от близкого';

  @override
  String get progWeeklyTitle => 'Итоги недели';

  @override
  String get progWeeklySub => 'Победы, триггеры, экономия';

  @override
  String progMaintenance(String title) {
    return 'Режим закрепления · $title';
  }

  @override
  String get progSmokedOne => 'Отметить сигарету';

  @override
  String get goalHeader => 'Цель';

  @override
  String get goalSet => 'Поставить цель';

  @override
  String get goalSetSub => 'На что копишь? Деньги станут ближе';

  @override
  String goalReached(String amount) {
    return 'Цель достигнута! $amount накоплено.';
  }

  @override
  String goalProgress(String saved, String target) {
    return '$saved из $target';
  }

  @override
  String goalDaysLeft(int n, String unit) {
    return ' · осталось примерно $n $unit';
  }

  @override
  String get sosButton => 'Хочу курить — помогите';

  @override
  String get progBeforeStart => 'До старта';

  @override
  String progStartOn(String date) {
    return 'Старт: $date';
  }

  @override
  String get progSmokeFree => 'Без сигарет';

  @override
  String progDay(int n) {
    return 'День программы: $n';
  }

  @override
  String progRelapses(int n) {
    return ' · срывов: $n';
  }

  @override
  String get progLimitToday => 'Лимит на сегодня';

  @override
  String progDayQuitOn(int n, String date) {
    return 'День программы: $n. Совсем бросаешь $date.';
  }

  @override
  String get dayClean => 'без срывов';

  @override
  String get dayRelapse => 'срыв';

  @override
  String get dayNotStarted => 'до старта';

  @override
  String durDH(int d, int h) {
    return '$d дн $h ч';
  }

  @override
  String durHM(int h, int m) {
    return '$h ч $m мин';
  }

  @override
  String get statSaved => 'Сэкономлено';

  @override
  String get statAvoided => 'Не выкурено';

  @override
  String get statLife => 'Плюс к жизни';

  @override
  String get progAllMilestones => 'Все вехи здоровья пройдены';

  @override
  String progNextMilestone(String title) {
    return 'Следующая веха · $title';
  }

  @override
  String get sosTip1 => 'Выпей стакан холодной воды маленькими глотками';

  @override
  String get sosTip2 => 'Пройдись или сделай 10 приседаний';

  @override
  String get sosTip3 => 'Пожуй жвачку или погрызи морковь';

  @override
  String get sosTip4 => 'Умойся холодной водой';

  @override
  String get sosTip5 => 'Напиши другу или близкому';

  @override
  String get sosFallbackWhy =>
      'Большая часть пути уже позади. Не сдавайся сейчас.';

  @override
  String get sosPhoneFail => 'Не удалось открыть телефон';

  @override
  String get sosOvercameSnack => 'Молодец! Ещё одна тяга позади.';

  @override
  String get sosTitle => 'Тяга пройдёт';

  @override
  String get sosTimeDone => 'Пять минут прошло';

  @override
  String get sosTimeLeft => 'Осталось';

  @override
  String get sosWeakened => 'Тяга должна ослабнуть. Получилось!';

  @override
  String get sosLasts => 'Обычно тяга длится 3–5 минут. Просто переживи её.';

  @override
  String get sosInhale => 'Вдох…';

  @override
  String get sosExhale => 'Выдох…';

  @override
  String get sosDistract => 'Чем отвлечься';

  @override
  String get sosWhatTriggered => 'Что вызвало тягу?';

  @override
  String get sosWhatHelped => 'Что помогло?';

  @override
  String get sosCallFriend => 'Позвонить другу';

  @override
  String sosCallName(String name) {
    return 'Позвонить: $name';
  }

  @override
  String get sosOvercame => 'Тяга прошла';

  @override
  String get sosSmokedAnyway => 'Не удалось удержаться';

  @override
  String get coWater => 'Вода';

  @override
  String get coWalk => 'Прогулка';

  @override
  String get coBreath => 'Дыхание';

  @override
  String get coGum => 'Жвачка';

  @override
  String get coCall => 'Звонок другу';

  @override
  String get coSquats => 'Приседания';

  @override
  String get coWash => 'Умывание';

  @override
  String get setTitle => 'Настройки';

  @override
  String get setByPlan => 'По плану';

  @override
  String get setReminders => 'Напоминания';

  @override
  String get setRemindersSub =>
      'Утренняя мотивация, вечерний чек-ин и предупреждение перед опасным временем';

  @override
  String get setNoPermission =>
      'Нет разрешения на уведомления. Разреши их в настройках системы.';

  @override
  String get setPlan => 'План';

  @override
  String get setStartDate => 'Дата старта';

  @override
  String get setMode => 'Способ';

  @override
  String get setLimit => 'Лимит в день';

  @override
  String get setLimitPlan => 'Сейчас по плану';

  @override
  String get setLimitCustom => 'Установлен тобой';

  @override
  String get setCurrency => 'Валюта';

  @override
  String get setCurrencyNone => 'Не задана';

  @override
  String get setCommunity => 'Сообщество и ИИ';

  @override
  String get setServerFooter =>
      'Сервер нужен для ленты и близких. Подключение анонимное: приложение получает случайный псевдоним.';

  @override
  String get setServer => 'Сервер';

  @override
  String setConnectedAs(String nick) {
    return 'Подключён как $nick';
  }

  @override
  String get setNotConnected => 'Не подключён';

  @override
  String get setDisconnect => 'Отключить и удалить мои данные';

  @override
  String get setDisconnectSub =>
      'Посты, связи и сводка будут удалены с сервера';

  @override
  String get setDisconnectQ => 'Отключить сервер?';

  @override
  String get setDisconnectMsg => 'Твои данные на сервере будут удалены.';

  @override
  String get setSubscription => 'Подписка';

  @override
  String get setSubActive => 'Активна';

  @override
  String get setSubFeatures => 'Итоги недели, виджеты';

  @override
  String get setData => 'Данные';

  @override
  String get setReset => 'Начать заново';

  @override
  String get setResetSub => 'Удалит профиль, дневник и срывы';

  @override
  String get setResetQ => 'Начать заново?';

  @override
  String get setResetMsg => 'Все данные будут удалены.';

  @override
  String get setFriend => 'Друг для звонка в SOS';

  @override
  String get setFriendNone => 'Не задан';

  @override
  String get setRemoveContact => 'Удалить контакт';

  @override
  String get curTitle => 'Валюта';

  @override
  String get friendTitle => 'Кому звонить в трудную минуту?';

  @override
  String get friendName => 'Имя';

  @override
  String get friendPhone => 'Телефон';

  @override
  String get friendBadPhone => 'Введи корректный номер';

  @override
  String get friendFromContacts => 'Выбрать из контактов';

  @override
  String relMsg(int days, String money) {
    return 'Это часть пути. Ты уже $days дн. в программе, сэкономлено $money. Продолжаем!';
  }

  @override
  String get relTitle => 'Бывает. Это не конец';

  @override
  String get relBody =>
      'Срыв не обнуляет твой прогресс. Дни в программе, деньги и достижения остаются с тобой. Важно понять, что пошло не так, и продолжить.';

  @override
  String get relHowMany => 'Сколько сигарет выкурено?';

  @override
  String get relTrigger => 'Что спровоцировало?';

  @override
  String get relSave => 'Записать и продолжить';

  @override
  String get goalNew => 'Новая цель';

  @override
  String get goalSheetSub => 'На что хочешь потратить сэкономленные деньги?';

  @override
  String get goalName => 'Название';

  @override
  String get goalNameHint => 'Например, кроссовки';

  @override
  String get goalAmount => 'Сумма';

  @override
  String goalAmountCur(String cur) {
    return 'Сумма, $cur';
  }

  @override
  String get goalDelete => 'Удалить цель';

  @override
  String get diaryTitle => 'Дневник';

  @override
  String get diaryAdd => 'Добавить запись';

  @override
  String diaryEntries(int n) {
    return 'Записи · $n';
  }

  @override
  String get diaryNoTrigger => 'Без триггера';

  @override
  String diaryStrength(int n) {
    return ' · сила $n/5';
  }

  @override
  String diaryHelped(String what) {
    return ' · помогло: $what';
  }

  @override
  String get diaryEmptyTitle => 'Пока пусто';

  @override
  String get diaryEmptyBody =>
      'Записей пока нет. Отмечай моменты, когда тянет курить, и приложение найдёт твои триггеры.';

  @override
  String get diaryNeedMore =>
      'Добавь ещё пару записей, и здесь появятся твои закономерности.';

  @override
  String diaryMostOften(String trigger) {
    return 'Чаще всего тянет: $trigger.';
  }

  @override
  String diaryPeak(String hour) {
    return 'Пик тяги около $hour:00. В это время пришлём напоминание.';
  }

  @override
  String get diaryPatterns => 'Твои закономерности';

  @override
  String get diaryNewEntry => 'Новая запись';

  @override
  String get diaryIntensity => 'Сила тяги';

  @override
  String get diaryNote => 'Заметка';

  @override
  String get riskTitle => 'Скоро опасное время';

  @override
  String get riskUsually => 'Обычно в это время тянет курить.';

  @override
  String riskUsuallyTrigger(String trigger) {
    return 'Обычно в это время тянет курить ($trigger).';
  }

  @override
  String riskHelped(String what) {
    return 'В прошлый раз помогло: $what.';
  }

  @override
  String get riskPlan => 'Приготовь план.';

  @override
  String get healthTitle => 'Здоровье';

  @override
  String get healthTabTimeline => 'Таймлайн';

  @override
  String get healthTabAchievements => 'Достижения';

  @override
  String get healthTabMetrics => 'Показатели';

  @override
  String get healthTimelineLater =>
      'Таймлайн запустится, когда начнётся полный отказ.';

  @override
  String healthUnlocked(int n, int total) {
    return 'Получено $n из $total';
  }

  @override
  String get hm1t => '20 минут';

  @override
  String get hm1d => 'Пульс и давление приходят в норму.';

  @override
  String get hm2t => '8 часов';

  @override
  String get hm2d =>
      'Уровень угарного газа в крови снижается, кислорода становится больше.';

  @override
  String get hm3t => '24 часа';

  @override
  String get hm3d => 'Риск сердечного приступа начинает снижаться.';

  @override
  String get hm4t => '48 часов';

  @override
  String get hm4d =>
      'Обоняние и вкус заметно улучшаются, никотин выводится из организма.';

  @override
  String get hm5t => '72 часа';

  @override
  String get hm5d => 'Дышать становится легче, бронхи расслабляются.';

  @override
  String get hm6t => '2 недели';

  @override
  String get hm6d =>
      'Улучшается кровообращение, легче ходить и заниматься спортом.';

  @override
  String get hm7t => '1 месяц';

  @override
  String get hm7d => 'Кашель и одышка уменьшаются, легкие начинают очищаться.';

  @override
  String get hm8t => '3 месяца';

  @override
  String get hm8d => 'Функция лёгких заметно улучшается.';

  @override
  String get hm9t => '1 год';

  @override
  String get hm9d =>
      'Риск ишемической болезни сердца вдвое ниже, чем у курильщика.';

  @override
  String get hdPlusTitle => 'Показатели здоровья в NoSmoke+';

  @override
  String get hdPlusBody =>
      'Смотри, как менялся твой пульс покоя и активность после отказа от курения.';

  @override
  String get learnMore => 'Подробнее';

  @override
  String get hdRealTitle => 'Покажем реальный прогресс';

  @override
  String get hdRealBody =>
      'Подключи Apple Health или Health Connect: мы только читаем пульс покоя и шаги и сравниваем период до отказа с последними двумя неделями. Данные остаются на устройстве.';

  @override
  String get hdDenied =>
      'Доступ не выдан. Разреши чтение в настройках здоровья.';

  @override
  String get hdUnavailable =>
      'На этом устройстве данные о здоровье недоступны.';

  @override
  String get hdConnect => 'Подключить здоровье';

  @override
  String get hdTooLittle =>
      'Пока мало данных. Нужно хотя бы 3 дня с пульсом или шагами после отказа от курения.';

  @override
  String get hdLast2Weeks => 'За последние 2 недели';

  @override
  String get hdFooter =>
      'Сравнение с двумя неделями до отказа. Это не медицинская оценка.';

  @override
  String get hdRestingHr => 'Пульс покоя';

  @override
  String get hdBpm => 'уд/мин';

  @override
  String get hdSteps => 'Шагов в день';

  @override
  String hdDelta(String sign, int value, String unit) {
    return '$sign$value$unit к периоду до отказа';
  }

  @override
  String get achSeed => 'Семя';

  @override
  String get achSprout => 'Росток';

  @override
  String get achShoot => 'Побег';

  @override
  String get achBud => 'Бутон';

  @override
  String get achBloom => 'Цветение';

  @override
  String get achTree => 'Крепкое дерево';

  @override
  String get achCrown => 'Золотая крона';

  @override
  String get achBreath => 'Первый вдох';

  @override
  String get achAir => 'Чистый воздух';

  @override
  String get achLungs => 'Полные лёгкие';

  @override
  String achDaysTitle(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n дней',
      many: '$n дней',
      few: '$n дня',
      one: '$n день',
    );
    return '$_temp0';
  }

  @override
  String achDaysDesc(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n дней',
      many: '$n дней',
      few: '$n дня',
      one: '$n день',
    );
    return '$_temp0 без сигарет';
  }

  @override
  String achCigsTitle(int n) {
    return '$n сигарет';
  }

  @override
  String achCigsDesc(int n) {
    return '$n сигарет не выкурено';
  }

  @override
  String achPillDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n ДНЕЙ',
      many: '$n ДНЕЙ',
      few: '$n ДНЯ',
      one: '$n ДЕНЬ',
    );
    return '$_temp0';
  }

  @override
  String achPillCigs(int n) {
    return '$n ШТ';
  }

  @override
  String achProgDays(int cur, int val) {
    return 'Лучшая серия: $cur из $val дней';
  }

  @override
  String achProgCigs(int cur, int val) {
    return '$cur из $val сигарет';
  }

  @override
  String get achNew => 'НОВОЕ ДОСТИЖЕНИЕ';

  @override
  String get achGreat => 'Круто!';

  @override
  String get wd1 => 'понедельник';

  @override
  String get wd2 => 'вторник';

  @override
  String get wd3 => 'среду';

  @override
  String get wd4 => 'четверг';

  @override
  String get wd5 => 'пятницу';

  @override
  String get wd6 => 'субботу';

  @override
  String get wd7 => 'воскресенье';

  @override
  String get weekLetters => 'Пн,Вт,Ср,Чт,Пт,Сб,Вс';

  @override
  String get wrAdviceRelapse =>
      'Срыв на этой неделе — не провал. Запиши, что его спровоцировало, и заранее подготовь замену на этот момент.';

  @override
  String get wrAdviceNoHelper => 'Придумай, чем заменить этот момент.';

  @override
  String wrAdviceHelper(String what) {
    return 'В такие моменты помогало: $what.';
  }

  @override
  String wrAdviceTrigger(String trigger, String helper) {
    return 'Главный триггер недели — $trigger. $helper';
  }

  @override
  String get wrAdviceCalm =>
      'Спокойная неделя. Так держать. Если тяга вернётся, отметь её в дневнике.';

  @override
  String get wrAdviceTrack =>
      'Отмечай, что вызывает тягу: через пару недель приложение покажет твои закономерности.';

  @override
  String get wrShareTitle => 'Моя неделя без сигарет:';

  @override
  String wrShareClean(int n, int total) {
    return 'Дней без срывов: $n из $total';
  }

  @override
  String wrShareAvoided(int n) {
    return 'Не выкурено: $n';
  }

  @override
  String wrShareSaved(String amount) {
    return 'Сэкономлено: $amount';
  }

  @override
  String wrShareCravings(int n, int total) {
    return 'Тяга пережита: $n из $total';
  }

  @override
  String get wrTitle => 'Итоги недели';

  @override
  String wrOf(int n) {
    return ' из $n';
  }

  @override
  String get wrCleanDays => 'Дней без срывов';

  @override
  String get wrAvoided => 'Не выкурено';

  @override
  String get wrSaved => 'Сэкономлено';

  @override
  String get wrCravings => 'Тяга пережита';

  @override
  String wrOfPair(int n, int total) {
    return '$n из $total';
  }

  @override
  String get wrRelapses => 'Срывов';

  @override
  String get wrHardestDay => 'Самый тяжёлый день';

  @override
  String get wrTopTrigger => 'Главный триггер';

  @override
  String get wrTopHelper => 'Чаще всего помогало';

  @override
  String get wrNextWeek => 'На следующую неделю';

  @override
  String get wrShareBtn => 'Поделиться итогами';

  @override
  String get chUnitDays => 'дней';

  @override
  String get chUnitTimes => 'раз';

  @override
  String get ch1t => 'Неделя без срывов';

  @override
  String get ch1d => '7 дней подряд без срывов';

  @override
  String get ch2t => 'Две недели без срывов';

  @override
  String get ch2d => '14 дней подряд без срывов';

  @override
  String get ch3t => 'Месяц без срывов';

  @override
  String get ch3d => '30 дней подряд без срывов';

  @override
  String get ch4t => '10 побед над тягой';

  @override
  String get ch4d => '10 раз отметить в дневнике, что тяга пройдена';

  @override
  String get ch5t => '30 побед над тягой';

  @override
  String get ch5d => '30 раз отметить в дневнике, что тяга пройдена';

  @override
  String get chHeader => 'Вызовы';

  @override
  String get chDone => 'Выполнено!';

  @override
  String chProgress(int n, int goal, String unit) {
    return '$n из $goal $unit';
  }

  @override
  String get chAccept => 'Принять вызов';

  @override
  String get chRestart => 'Начать заново';

  @override
  String get chLeave => 'Выйти';

  @override
  String get remMorningTitle => 'Доброе утро!';

  @override
  String get remMorningBody => 'Ещё один день без сигарет. У тебя получится.';

  @override
  String remMorningWhy(String why) {
    return 'Твоя причина: $why. Сегодня ты справишься.';
  }

  @override
  String get remEveningTitle => 'Как прошёл день?';

  @override
  String get remEveningBody => 'Отметь, была ли тяга. Это занимает полминуты.';

  @override
  String get remWeeklyTitle => 'Итоги недели готовы';

  @override
  String get remWeeklyBody =>
      'Посмотри, как прошла твоя неделя: победы, триггеры и экономия.';

  @override
  String get notifChannel => 'Ежедневная поддержка';

  @override
  String get notifChannelDesc => 'Напоминания и поддержка в трудные моменты';

  @override
  String get mt1t => 'Стресс — главный риск';

  @override
  String get mt1b =>
      'Через 3 месяца срывы чаще всего случаются из-за стресса. Заведи 2–3 безопасных способа разгрузки: прогулка, дыхание, звонок.';

  @override
  String get mt2t => 'Не «одну для вкуса»';

  @override
  String get mt2b =>
      'Одна сигарета почти всегда возвращает привычку. Решение «я не курю» проще, чем решение «сколько можно».';

  @override
  String get mt3t => 'Держи вехи здоровья на виду';

  @override
  String get mt3b =>
      'Открывай раздел «Здоровье» раз в неделю: видимый прогресс поддерживает мотивацию лучше, чем сила воли.';

  @override
  String get mt4t => 'Двигайся';

  @override
  String get mt4b =>
      'Регулярная активность снижает тягу и помогает не набрать вес, частую причину возвращения к курению.';

  @override
  String get pfWeekly => 'Итоги недели';

  @override
  String get pfWidgets => 'Виджеты и Apple Watch';

  @override
  String get pfHealth => 'Показатели здоровья';

  @override
  String get pwTitle => 'Больше поддержки, когда она нужна';

  @override
  String get pwFreeForever =>
      'SOS, счётчик, дневник и напоминания остаются бесплатными навсегда.';

  @override
  String pwFeatureIncluded(String feature) {
    return '«$feature» входит в подписку. SOS, счётчик, дневник и напоминания остаются бесплатными.';
  }

  @override
  String get pwIncluded => 'Что входит';

  @override
  String get pwStoreDown => 'Магазин сейчас недоступен. Попробуй позже.';

  @override
  String get pwRestore => 'Восстановить покупки';

  @override
  String get pwPending =>
      'Оплата ждёт подтверждения. NoSmoke+ включится, как только она пройдёт.';

  @override
  String get pwBuyFailed => 'Покупка не прошла. Попробуй позже.';

  @override
  String get pwRestoreNone => 'Активной подписки на этом аккаунте не нашлось.';

  @override
  String get wgSoon => 'Скоро старт';

  @override
  String wgSaved(String amount) {
    return 'Сэкономлено: $amount';
  }

  @override
  String wgDays(int n) {
    return 'Дней в программе: $n';
  }

  @override
  String get cmAsk => 'Попроси поддержки';

  @override
  String get cmAskBody =>
      'Поделись прогрессом с друзьями и близкими. Их поддержка помогает не сорваться.';

  @override
  String get cmShareProgress => 'Поделиться прогрессом';

  @override
  String get cmTips => 'Советы';

  @override
  String get cmLovedTitle => 'Близкие';

  @override
  String get cmLovedBody =>
      'Пригласи близкого человека: он увидит твои дни без сигарет и сможет присылать ободрение. Или стань поддержкой для друга. Для этого нужен сервер.';

  @override
  String cmSosAt(String nick, String when) {
    return 'SOS от $nick · $when';
  }

  @override
  String get cmSosBody => 'Самое время написать пару тёплых слов.';

  @override
  String get cmMyLoved => 'Мои близкие';

  @override
  String get cmPrivacy =>
      'Близкие видят только дни без сигарет и дни в программе. Деньги, срывы и дневник не передаются.';

  @override
  String get cmNoOne => 'Пока никого. Пригласи близкого по коду.';

  @override
  String cmSince(String date) {
    return 'С $date';
  }

  @override
  String cmDisconnect(String nick) {
    return 'Отключить $nick';
  }

  @override
  String get cmInvite => 'Пригласить близкого';

  @override
  String get cmISupport => 'Я поддерживаю';

  @override
  String cmFriendStats(String free, String prog) {
    return '$free без сигарет · в программе $prog';
  }

  @override
  String get cmCheer => 'Поддержать';

  @override
  String get cmEnterCode => 'Ввести код друга';

  @override
  String get cmInviteCode => 'Код приглашения';

  @override
  String get cmInviteCodeSub => 'Действует 7 дней и подходит одному человеку.';

  @override
  String get cmSendCode => 'Отправить код';

  @override
  String cmInviteText(String code) {
    return 'Я бросаю курить и прошу тебя поддержать меня. Установи NoSmoke, открой «Сообщество → Поддержка → Ввести код друга» и введи код: $code';
  }

  @override
  String cmNowSupporting(String nick) {
    return 'Теперь ты поддерживаешь: $nick';
  }

  @override
  String get cmFriendCode => 'Код друга';

  @override
  String get cmFriendCodeSub => 'Введи 6 символов из приглашения.';

  @override
  String get cmConnect => 'Подключиться';

  @override
  String get cmSent => 'Сообщение отправлено';

  @override
  String cmCheerTitle(String nick) {
    return 'Поддержать: $nick';
  }

  @override
  String cmDaysFree(String n) {
    return '$n без сигарет';
  }

  @override
  String get cmOrWrite => 'ИЛИ НАПИШИ СВОЁ';

  @override
  String get cmSend => 'Отправить';

  @override
  String get cmFeedTitle => 'Лента сообщества';

  @override
  String get cmFeedBody =>
      'Здесь люди анонимно делятся успехами и поддерживают друг друга. Лента работает через сервер: подключи его, и она появится.';

  @override
  String cmYouAre(String nick) {
    return 'Ты: $nick';
  }

  @override
  String get cmWrite => 'Написать';

  @override
  String get cmRules =>
      'Анонимно. Без ссылок и оскорблений. Нарушения можно скрыть жалобой.';

  @override
  String get retry2 => 'Повторить';

  @override
  String get cmQuiet =>
      'Пока тихо. Напиши первым: поделись, как проходит твой день.';

  @override
  String get cmFeed => 'Лента';

  @override
  String get cmPostActions => 'Действия с постом';

  @override
  String get cmReport => 'Пожаловаться';

  @override
  String get cmNewPost => 'Новая запись';

  @override
  String get cmNewPostSub => 'Её увидят все. Не пиши личные данные.';

  @override
  String get cmPostHint => 'Как проходит твой день без сигарет?';

  @override
  String get cmPublish => 'Опубликовать';

  @override
  String get cmComments => 'Комментарии';

  @override
  String get cmNoComments => 'Пока нет комментариев.';

  @override
  String get cmCommentHint => 'Напиши поддерживающее слово';

  @override
  String get cmTitle => 'Сообщество';

  @override
  String get cmTabChallenges => 'Награды';

  @override
  String get cmTabFeed => 'Лента';

  @override
  String get cmTabSupport => 'Поддержка';

  @override
  String get cmConnectServer => 'Подключить сервер';

  @override
  String get tip1t => 'Тяга проходит сама';

  @override
  String get tip1b =>
      'Острая тяга длится 3–5 минут. Пережди её: выпей воды, подыши, займи руки. Кнопка SOS на главном экране поможет.';

  @override
  String get tip2t => 'Расскажи близким';

  @override
  String get tip2b =>
      'Люди, которые делятся планом с друзьями или семьёй, чаще доводят дело до конца. Поделись прогрессом и попроси поддержки.';

  @override
  String get tip3t => 'Знай свои триггеры';

  @override
  String get tip3b =>
      'Кофе, стресс, алкоголь, перекуры в компании. Веди дневник, и приложение покажет, когда тебя ждёт опасное время.';

  @override
  String get tip4t => 'Замени ритуал';

  @override
  String get tip4b =>
      'Привычка держится на ритуале. На месте перекура сделай что-то другое: прогулка, чай, несколько вдохов у окна.';

  @override
  String get tip5t => 'Срыв — не провал';

  @override
  String get tip5b =>
      'Большинство людей бросают не с первой попытки. Запиши срыв, пойми причину и продолжай. Прогресс не обнуляется.';

  @override
  String get tip6t => 'Поговори с врачом';

  @override
  String get tip6b =>
      'Никотинзаместительная терапия и консультация врача заметно повышают шансы, особенно при большом стаже.';

  @override
  String get shSoon =>
      'Решение принято: бросаю курить и скоро начинаю. Поддержи меня!';

  @override
  String shDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n дней',
      many: '$n дней',
      few: '$n дня',
      one: '$n день',
    );
    return 'Я не курю уже $_temp0!';
  }

  @override
  String shOnWay(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n дней',
      many: '$n дней',
      few: '$n дня',
      one: '$n день',
    );
    return 'Я бросаю курить, и я уже $_temp0 в пути!';
  }

  @override
  String shStats(int n, String amount) {
    return 'Не выкурено сигарет: $n, сэкономлено: $amount.';
  }

  @override
  String get shAsk => 'Поддержи меня, мне это важно.';

  @override
  String get anon => 'Аноним';

  @override
  String get cheer1 => 'Ты молодец!';

  @override
  String get cheer2 => 'Я в тебя верю';

  @override
  String get cheer3 => 'Горжусь тобой';

  @override
  String get cheer4 => 'Держись, тяга пройдёт';

  @override
  String get cheer5 => 'Позвони мне, если тяжело';

  @override
  String get errInvalidCode => 'Код не найден или уже использован.';

  @override
  String get errExpired => 'Срок действия кода истёк. Попроси новый.';

  @override
  String get errOwnCode => 'Это твой собственный код.';

  @override
  String get errAlreadyLinked => 'Вы уже связаны.';

  @override
  String get errTooManySupporters => 'У этого человека уже максимум близких.';

  @override
  String get errRateLimited => 'Слишком часто. Подожди немного.';

  @override
  String get errNetwork => 'Нет связи с сервером.';

  @override
  String get errGeneric => 'Что-то пошло не так. Попробуй ещё раз.';

  @override
  String get errEmpty => 'Напиши хотя бы пару слов.';

  @override
  String get errTooLong => 'Слишком длинно, сократи текст.';

  @override
  String get errLinks => 'Ссылки в сообщениях запрещены.';

  @override
  String get errInappropriate => 'Сообщение нарушает правила сообщества.';

  @override
  String get srvBadUrl => 'Неверный адрес сервера.';

  @override
  String get srvNetwork => 'Не удалось связаться с сервером.';

  @override
  String get srvError => 'Сервер ответил ошибкой.';

  @override
  String get srvTitle => 'Сервер сообщества';

  @override
  String get srvBody => 'Нужен для ленты и близких. Подключение анонимное.';

  @override
  String get srvHint => 'https://адрес-сервера';

  @override
  String get srvConnect => 'Подключить';

  @override
  String get shCardTitle => 'Твой прогресс';

  @override
  String get shCardSend => 'Поделиться';

  @override
  String get shCardCaption => 'Каждый день без сигарет на счету. #NoSmoke';

  @override
  String get shCardRow => 'Поделиться карточкой прогресса';

  @override
  String get shCardRowSub => 'Картинка для сторис или чата';

  @override
  String get setPrivacy => 'Конфиденциальность';

  @override
  String get setAnalytics => 'Анонимная статистика';

  @override
  String get setAnalyticsSub =>
      'Помогает улучшать приложение: на каких шагах люди уходят, помогает ли SOS. Без имён, дневника и данных о здоровье.';

  @override
  String get pwLegal =>
      'Подписка продлевается автоматически по указанной цене, если не отменить её минимум за 24 часа до конца периода. Оплата списывается с аккаунта магазина. Управлять подпиской и отменить её можно в настройках аккаунта магазина.';

  @override
  String get pwTerms => 'Условия использования';

  @override
  String get pwPrivacyPolicy => 'Политика конфиденциальности';

  @override
  String get setPrivacyPolicy => 'Политика конфиденциальности';

  @override
  String get curSearch => 'Название или код';

  @override
  String get curSuggested => 'Предлагаем';

  @override
  String get curAll => 'Все валюты';

  @override
  String curUse(String value) {
    return 'Использовать «$value»';
  }

  @override
  String get curCustomHint =>
      'Нет в списке? Введи символ или код, до 5 знаков.';

  @override
  String get curCustomName => 'Своя валюта';

  @override
  String get curNothing =>
      'Ничего не нашлось. Введи символ или код короче — до 5 знаков.';

  @override
  String get curChoose => 'Валюта';

  @override
  String spanDHM(int d, int h, String m) {
    return '$d дн $h ч $m мин';
  }

  @override
  String spanHM(int h, String m) {
    return '$h ч $m мин';
  }

  @override
  String get today => 'Сегодня';

  @override
  String get yesterday => 'Вчера';

  @override
  String progStreakNow(String span) {
    return 'Текущая серия: $span';
  }

  @override
  String progBest(int n, String unit) {
    return ' · лучшая серия: $n $unit';
  }

  @override
  String get onbPriceNeeded => 'Укажи цену пачки и валюту, чтобы продолжить';

  @override
  String sosPassesIn(String time) {
    return 'Тяга ослабнет через $time';
  }

  @override
  String get sosLogTitle => 'Тяга позади';

  @override
  String get sosLogBody =>
      'Отметь, что её вызвало и что помогло. Так приложение найдёт твои закономерности.';

  @override
  String get setCigsPerDay => 'Сигарет в день';

  @override
  String get setPackPrice => 'Цена пачки';

  @override
  String get setCigsPerPack => 'Сигарет в пачке';

  @override
  String get setPlanFooter => 'Изменения пересчитают экономию и вехи здоровья.';

  @override
  String healthReachedOn(String date) {
    return 'Пройдено $date';
  }

  @override
  String get onbProp1 => 'Помощь в момент тяги: кнопка SOS и дыхание';

  @override
  String get onbProp2 => 'Сколько денег и здоровья ты возвращаешь';

  @override
  String get onbProp3 => 'Всё хранится только на твоём телефоне';

  @override
  String get onbOwnWordsHint => 'Например: хочу бегать по утрам без одышки';

  @override
  String get onbCostNow => 'Сейчас на сигареты уходит';

  @override
  String onbPerMonth(String amount) {
    return '$amount в месяц';
  }

  @override
  String get tomorrow => 'Завтра';

  @override
  String get onbOtherDate => 'Другая дата';

  @override
  String onbSchedule(String schedule) {
    return 'Лимит в день по неделям: $schedule';
  }

  @override
  String get onbYearSaved => 'За год сэкономишь';

  @override
  String onbFirstWin(String time) {
    return 'Первая победа — через $time';
  }

  @override
  String get onbStartWhen => 'Когда начинаем?';

  @override
  String yearsUnit(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'лет',
      many: 'лет',
      few: 'года',
      one: 'год',
    );
    return '$_temp0';
  }

  @override
  String get stepLess => 'Меньше';

  @override
  String get stepMore => 'Больше';

  @override
  String get wrCardCaption => 'Моя неделя без сигарет. #NoSmoke';

  @override
  String get pfCraving => 'Подробная аналитика тяги';

  @override
  String get caRow => 'Подробная аналитика';

  @override
  String get caRowSub => 'Когда тянет сильнее и что тебе помогает';

  @override
  String get caTitle => 'Аналитика тяги';

  @override
  String caNeedMore(int n) {
    return 'Ещё записей до аналитики: $n. Тогда здесь появится карта твоих опасных часов и личный рецепт, что помогает.';
  }

  @override
  String get caCravings => 'Тяг записано';

  @override
  String get caPassed => 'Пережито';

  @override
  String get caMap => 'Когда тянет';

  @override
  String get caNight => 'Ночь';

  @override
  String get caMorning => 'Утро';

  @override
  String get caDay => 'День';

  @override
  String get caEvening => 'Вечер';

  @override
  String caRiskiest(String when) {
    return 'Опаснее всего: $when. Запланируй на это время занятие заранее.';
  }

  @override
  String get caMapEmpty =>
      'Пока нет явного опасного времени — тяга распределена ровно.';

  @override
  String get caTriggers => 'Триггеры';

  @override
  String caTriggerSub(int n, int pct, String s) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n раза',
      many: '$n раз',
      few: '$n раза',
      one: '$n раз',
    );
    return '$_temp0 · пережито $pct% · сила $s';
  }

  @override
  String caHardest(String trigger) {
    return 'Труднее всего с триггером «$trigger». Продумай заранее, что сделаешь вместо сигареты.';
  }

  @override
  String get caHelpers => 'Что тебе помогает';

  @override
  String caHelperTimes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n раза',
      many: '$n раз',
      few: '$n раза',
      one: '$n раз',
    );
    return '$_temp0';
  }

  @override
  String get caNoHelpers =>
      'После SOS отмечай, что помогло, — здесь появится твой личный рецепт.';

  @override
  String get caTrend => 'Динамика';

  @override
  String get caThisWeek => 'Последние 7 дней';

  @override
  String get caLastWeek => '7 дней до этого';

  @override
  String caWeekValue(int n, String s) {
    return '$n · сила $s';
  }

  @override
  String get caTrendDown =>
      'Тяги стало меньше. Так и должно быть: с каждой неделей легче.';

  @override
  String get caTrendUp =>
      'Тяги стало больше. Так бывает из-за стресса или праздников — посмотри, какой триггер вырос.';

  @override
  String get caTrendSame => 'Тяга держится на том же уровне.';

  @override
  String get pfPlans => 'Планы «если — то»';

  @override
  String get plTitle => 'Планы «если — то»';

  @override
  String get plRowSub => 'Реши заранее, что сделаешь вместо сигареты';

  @override
  String get plIntro =>
      'Реши заранее, что сделаешь, когда сработает триггер. Готовый план выполняется почти сам: в момент тяги его не нужно придумывать. Перед опасным часом напомним о нём.';

  @override
  String get plNone => 'Нет плана';

  @override
  String plIf(String trigger) {
    return 'Если $trigger…';
  }

  @override
  String get plThen => '…то я';

  @override
  String get plOwn => 'Своими словами';

  @override
  String get plOwnHint => 'Например: выйду на балкон без сигарет';

  @override
  String get plDelete => 'Удалить план';

  @override
  String plIfThen(String trigger, String action) {
    return 'Если $trigger — $action';
  }

  @override
  String get plSosHeader => 'Твой план';

  @override
  String riskYourPlan(String action) {
    return 'Твой план: $action.';
  }

  @override
  String plCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n плана',
      many: '$n планов',
      few: '$n плана',
      one: '$n план',
    );
    return '$_temp0';
  }

  @override
  String get pfGoals => 'Несколько целей накопления';

  @override
  String get goalsTitle => 'Мои цели';

  @override
  String get goalsAll => 'Все цели и покупки';

  @override
  String goalsAllSub(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Ещё $n цели в очереди',
      many: 'Ещё $n целей в очереди',
      few: 'Ещё $n цели в очереди',
      one: 'Ещё $n цель в очереди',
    );
    return '$_temp0';
  }

  @override
  String get goalsIntro =>
      'Сэкономленное копится на цели по очереди: сначала на первую, потом на следующую.';

  @override
  String get goalsQueue => 'Копишь на';

  @override
  String get goalsAdd => 'Новая цель';

  @override
  String get goalsBought => 'Куплено на сэкономленное';

  @override
  String goalsBoughtOn(String amount, String date) {
    return '$amount · $date';
  }

  @override
  String goalsSpent(String amount) {
    return 'Вместо сигарет на себя уже потрачено $amount.';
  }

  @override
  String goalsFree(String amount) {
    return 'Ещё не распределено: $amount';
  }

  @override
  String get goalsEmpty =>
      'Пока нет целей. На что хочешь потратить сэкономленное?';

  @override
  String get goalBuy => 'Отметить покупку';

  @override
  String get goalFirst => 'Копить сначала на это';

  @override
  String get goalReachedBuy => 'Цель достигнута! Отметь покупку, когда купишь.';

  @override
  String get pfVoice => 'Голосовое послание себе';

  @override
  String get vcRow => 'Послание себе голосом';

  @override
  String get vcRowSub =>
      'Запиши в спокойную минуту — послушаешь, когда будет тяжело';

  @override
  String get vcTitle => 'Послание себе';

  @override
  String get vcIntro =>
      'Запиши 30–60 секунд: зачем ты бросаешь и что скажешь себе, когда будет тяжело. Послание будет в SOS. Свой голос помогает лучше чужих советов.';

  @override
  String get vcRecord => 'Записать';

  @override
  String get vcRerecord => 'Перезаписать';

  @override
  String get vcStopRec => 'Остановить запись';

  @override
  String vcRecording(String time) {
    return 'Идёт запись · $time';
  }

  @override
  String vcMax(int n) {
    return 'Не больше $n секунд.';
  }

  @override
  String vcListen(String time) {
    return 'Послушать себя · $time';
  }

  @override
  String get vcStopPlay => 'Остановить';

  @override
  String get vcDelete => 'Удалить послание';

  @override
  String vcRecordedOn(String date) {
    return 'Записано: $date';
  }

  @override
  String get vcNoMic =>
      'Нет доступа к микрофону. Разреши его в настройках телефона: Настройки → NoSmoke → Микрофон.';

  @override
  String get pfSos => 'Свои техники дыхания и советы в SOS';

  @override
  String get brCalm => 'Спокойное';

  @override
  String get brBox => 'Квадрат';

  @override
  String get brRelax => '4-7-8';

  @override
  String get brHold => 'Задержка';

  @override
  String get brCalmSub => 'Вдох 4 с, выдох 6 с. Длинный выдох успокаивает.';

  @override
  String get brBoxSub =>
      'Вдох, задержка, выдох, задержка — по 4 с. Собирает внимание.';

  @override
  String get brRelaxSub =>
      'Вдох 4 с, задержка 7 с, выдох 8 с. Помогает расслабиться.';

  @override
  String get sosSetRow => 'SOS: дыхание и свои советы';

  @override
  String get sosSetTitle => 'Настройки SOS';

  @override
  String get sosSetBreath => 'Техника дыхания';

  @override
  String get sosSetTips => 'Мои советы';

  @override
  String get sosSetTipsFooter =>
      'Они будут первыми в «Чем отвлечься». Что помогает именно тебе?';

  @override
  String get sosSetTipHint => 'Например: съесть яблоко';

  @override
  String get sosSetTipAdd => 'Добавить совет';

  @override
  String get setPersonal => 'Под себя';

  @override
  String get sosHealthRow => 'Записывать дыхание в «Здоровье»';

  @override
  String get sosHealthFooter =>
      'Время в SOS попадёт в Apple Health как «Минуты осознанности», если SOS был открыт хотя бы 30 секунд.';

  @override
  String get pfDoctor => 'Отчёт для врача в PDF';

  @override
  String get drRow => 'Отчёт для врача (PDF)';

  @override
  String get drRowSub => 'Стаж, срывы, тяга и триггеры — для приёма';

  @override
  String get drTitle => 'Отчёт для врача';

  @override
  String get drSubtitle => 'Сводка по отказу от курения';

  @override
  String drCreated(String date) {
    return 'Составлен: $date';
  }

  @override
  String get drBefore => 'Курение до отказа';

  @override
  String get drYears => 'Стаж курения';

  @override
  String get drPerDay => 'Сигарет в день';

  @override
  String get drMode => 'Способ отказа';

  @override
  String get drStart => 'Начало отказа';

  @override
  String get drProgress => 'Прогресс';

  @override
  String get drCleanDays => 'Дней без сигарет';

  @override
  String get drStreak => 'Текущая серия без сигарет';

  @override
  String get drBest => 'Лучшая серия';

  @override
  String get drAvoided => 'Не выкурено сигарет';

  @override
  String get drSmokedWeek => 'Выкурено по плану, в среднем в день за 7 дней';

  @override
  String get drRelapses => 'Срывы';

  @override
  String get drRelTotal => 'Всего срывов с начала';

  @override
  String drRelRecent(int n) {
    return 'Срывов за последние $n дней';
  }

  @override
  String drRelCigs(int n) {
    return 'Выкурено при срывах за $n дней';
  }

  @override
  String get drRelLast => 'Последний срыв';

  @override
  String drCravings(int n) {
    return 'Тяга (последние $n дней)';
  }

  @override
  String get drCravCount => 'Записано эпизодов тяги';

  @override
  String get drCravPassed => 'Пережито без сигареты';

  @override
  String get drCravStrength => 'Средняя сила (1–5)';

  @override
  String get drCravTriggers => 'Частые триггеры';

  @override
  String get drCravWhen => 'Чаще всего тянет';

  @override
  String get drNote =>
      'Отчёт составлен приложением NoSmoke по записям пользователя и не является медицинским документом.';

  @override
  String get drShareText => 'Мой отчёт об отказе от курения из NoSmoke';

  @override
  String get pfAppearance => 'Темы и иконки приложения';

  @override
  String get apRow => 'Оформление';

  @override
  String get apTitle => 'Оформление';

  @override
  String get apTheme => 'Цветовая тема';

  @override
  String get apIcon => 'Иконка приложения';

  @override
  String get apPaper => 'Бумага';

  @override
  String get apStone => 'Камень';

  @override
  String get apSage => 'Шалфей';

  @override
  String get apSky => 'Небо';

  @override
  String get apIconClassic => 'Классика';

  @override
  String get apIconGraphite => 'Графит';

  @override
  String get apIconOcean => 'Океан';

  @override
  String get apIconViolet => 'Фиалка';

  @override
  String get apFooter =>
      'Красная кнопка SOS и зелёные отметки успеха не меняются: они подсказывают, что важно.';

  @override
  String get pfProgram => 'Программа на 30 дней';

  @override
  String get pgTitle => 'Программа на 30 дней';

  @override
  String pgDay(int n) {
    return 'День $n из 30';
  }

  @override
  String get pgDone => 'Сделано';

  @override
  String get pgDoneMark => 'Выполнено';

  @override
  String pgOpensIn(int n, String unit) {
    return 'Откроется через $n $unit';
  }

  @override
  String get pgAll => 'Вся программа';

  @override
  String pgProgress(int done) {
    return 'Выполнено $done из 30';
  }

  @override
  String get pgFinished => 'Программа пройдена! 30 дней позади.';

  @override
  String get pgBefore => 'Программа начнётся в первый день без сигарет.';

  @override
  String get pg1T => 'Чистое пространство';

  @override
  String get pg1B =>
      'Убери всё, что напоминает о сигаретах: зажигалки, пепельницы, пачки в карманах и в машине.';

  @override
  String get pg2T => 'Вода под рукой';

  @override
  String get pg2B =>
      'Выпей сегодня 8 стаканов воды. Когда тянет, сделай несколько глотков холодной воды.';

  @override
  String get pg3T => 'Самые трудные дни';

  @override
  String get pg3B =>
      'Дни 2–3 обычно самые тяжёлые: никотин уходит из организма. При первой тяге открой SOS и пройди дыхание до конца.';

  @override
  String get pg4T => 'Новый ритуал';

  @override
  String get pg4B =>
      'Какой момент дня сильнее всего связан с сигаретой? Придумай для него новый ритуал.';

  @override
  String get pg5T => 'Скажи близкому';

  @override
  String get pg5B =>
      'Расскажи одному человеку, что бросаешь, и попроси поддержать в трудную минуту.';

  @override
  String get pg6T => 'Движение';

  @override
  String get pg6B =>
      '10 минут быстрой ходьбы снижают тягу. Пройдись сегодня вместо перекура.';

  @override
  String get pg7T => 'Первая неделя';

  @override
  String get pg7B =>
      'Неделя позади! Посмотри, сколько уже сэкономлено, и выбери, на что потратить.';

  @override
  String get pg8T => 'Кофе по-новому';

  @override
  String get pg8B =>
      'Если кофе — триггер, поменяй место, кружку или время. Пусть кофе станет другим ритуалом.';

  @override
  String get pg9T => 'Сон';

  @override
  String get pg9B =>
      'Отказ может сбивать сон. Ложись в одно время и не пей кофе после 15:00.';

  @override
  String get pg10T => 'Стресс';

  @override
  String get pg10B =>
      'Сигарета не снимает стресс, она снимает только отмену никотина. При напряжении попробуй дыхание.';

  @override
  String get pg11T => 'Перекус';

  @override
  String get pg11B =>
      'Аппетит может вырасти. Держи под рукой полезный перекус: орехи, морковь, яблоки.';

  @override
  String get pg12T => 'Алкоголь';

  @override
  String get pg12B =>
      'В первые недели алкоголь сильно повышает риск срыва. Продумай, как пройдёт ближайшая встреча.';

  @override
  String get pg13T => 'Дневник тяги';

  @override
  String get pg13B =>
      'Сегодня записывай каждую тягу: что было перед ней и что помогло.';

  @override
  String get pg14T => 'Две недели';

  @override
  String get pg14B =>
      'Кровообращение улучшается. Поднимись по лестнице — заметна ли разница?';

  @override
  String get pg15T => 'Мысль-ловушка';

  @override
  String get pg15B =>
      '«Одна не повредит» — главная ловушка. Напиши заранее, что ответишь себе на эту мысль.';

  @override
  String get pg16T => 'Награда';

  @override
  String get pg16B => 'Порадуй себя чем-то на сэкономленные деньги.';

  @override
  String get pg17T => 'Занять руки';

  @override
  String get pg17B =>
      'Найди предмет для рук: ручка, эспандер, чётки. Держи его там, где раньше была пачка.';

  @override
  String get pg18T => 'Вкус и запах';

  @override
  String get pg18B => 'Вкусы стали ярче. Попробуй сегодня новое блюдо.';

  @override
  String get pg19T => 'Короткий отказ';

  @override
  String get pg19B =>
      'Подготовь фразу для курящей компании: «Спасибо, я не курю». Чем короче, тем легче.';

  @override
  String get pg20T => 'Срыв — не провал';

  @override
  String get pg20B =>
      'Если был срыв, разбери, что его вызвало, и добавь план «если — то» на этот случай.';

  @override
  String get pg21T => 'Три недели';

  @override
  String get pg21B =>
      'Новая привычка закрепляется. Вспомни, что изменилось с первого дня.';

  @override
  String get pg22T => 'Дыхание перед сном';

  @override
  String get pg22B =>
      'Попробуй технику 4-7-8 перед сном: вдох 4 с, задержка 7 с, выдох 8 с.';

  @override
  String get pg23T => 'Поделись опытом';

  @override
  String get pg23B =>
      'Расскажи кому-нибудь о своём пути. Это укрепляет и твоё решение.';

  @override
  String get pg24T => 'Против скуки';

  @override
  String get pg24B => 'Составь список из 5 дел на случай, когда станет скучно.';

  @override
  String get pg25T => 'Год вперёд';

  @override
  String get pg25B =>
      'Посчитай, сколько сэкономишь за год, и поставь большую цель.';

  @override
  String get pg26T => 'Новое утро';

  @override
  String get pg26B =>
      'Придумай утро без сигареты: стакан воды, растяжка, любимая музыка.';

  @override
  String get pg27T => 'Лёгкие очищаются';

  @override
  String get pg27B =>
      'Кашель может усилиться — так лёгкие очищаются. Больше гуляй на свежем воздухе.';

  @override
  String get pg28T => 'Послание в будущее';

  @override
  String get pg28B => 'Запиши голосом, каким ты будешь через год без сигарет.';

  @override
  String get pg29T => 'Рискованные дни';

  @override
  String get pg29B =>
      'Подумай о ближайших праздниках и поездках: что поможет не сорваться?';

  @override
  String get pg30T => 'Месяц!';

  @override
  String get pg30B =>
      'Месяц позади, дальше становится легче. Отметь это и продолжай: самое трудное уже пройдено.';

  @override
  String get pgOpenDay => 'Открыть день';

  @override
  String get wgSos => 'Хочу курить';

  @override
  String get laTitle => 'Тяга ослабнет через';

  @override
  String get pfCoach => 'ИИ-коуч без ограничений';

  @override
  String get coRow => 'ИИ-коуч';

  @override
  String get coRowSub => 'Ответит, когда тянет или трудно';

  @override
  String get coTitle => 'ИИ-коуч';

  @override
  String get coHello => 'Что сейчас происходит?';

  @override
  String get coHelloSub => 'Выбери подсказку или напиши своими словами.';

  @override
  String get coQuick1 => 'Тянет курить прямо сейчас';

  @override
  String get coQuick2 => 'Был срыв';

  @override
  String get coQuick3 => 'Сильный стресс';

  @override
  String get coQuick4 => 'Не могу уснуть';

  @override
  String get coPlaceholder => 'Напиши, что происходит';

  @override
  String get coSend => 'Отправить';

  @override
  String get coThinking => 'Коуч печатает…';

  @override
  String get coNote => 'Отвечает ИИ, это не врач.';

  @override
  String coLeft(int n) {
    return 'Бесплатно сегодня: $n.';
  }

  @override
  String get coConsentTitle => 'Отвечать с помощью ИИ?';

  @override
  String get coConsentBody =>
      'Твои сообщения и краткая сводка (дни без сигарет, срывы, триггеры, причина; без имени и контактов) уйдут на сервер NoSmoke и в Google Gemini, чтобы получить ответ. Google может использовать их для улучшения своих сервисов, а сотрудники Google — читать. Не пиши имён, адресов и того, что не хочешь показывать посторонним.';

  @override
  String get coAllow => 'Разрешить';

  @override
  String get coNotNow => 'Не сейчас';

  @override
  String get coOffline =>
      'Коуч работает через сервер NoSmoke. Подключи его в настройках.';

  @override
  String get coError =>
      'Не получилось ответить. Попробуй ещё раз или открой SOS.';

  @override
  String get coSos => 'Открыть SOS';

  @override
  String get coCrisis =>
      'Мне очень жаль, что тебе сейчас так тяжело. Это важнее, чем сигареты. Пожалуйста, поговори прямо сейчас с близким человеком или позвони в экстренную службу своей страны. Помощь есть.';

  @override
  String get setLanguage => 'Язык';

  @override
  String get setLanguageSystem => 'Как на устройстве';
}
