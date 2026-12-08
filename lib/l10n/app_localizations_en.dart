// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppL10nEn extends AppL10n {
  AppL10nEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'NoSmoke';

  @override
  String get tabHome => 'Home';

  @override
  String get tabDiary => 'Diary';

  @override
  String get tabHealth => 'Health';

  @override
  String get tabCommunity => 'Community';

  @override
  String get tabChallenges => 'Rewards';

  @override
  String get tabSettings => 'Settings';

  @override
  String get startupFailedTitle => 'Couldn\'t load\nyour data';

  @override
  String get startupFailedBody => 'Your progress is not lost.';

  @override
  String get retry => 'Try again';

  @override
  String get onbWelcomeTitle => 'You\'ve already taken the first step';

  @override
  String get onbWelcomeBody =>
      'Answer a few questions and we\'ll build a plan just for you. It takes a couple of minutes.';

  @override
  String get onbStart => 'Start';

  @override
  String get onbReady => 'Let\'s go';

  @override
  String get onbSkip => 'Skip';

  @override
  String get onbNext => 'Next';

  @override
  String get onbCigsTitle => 'How many cigarettes do you smoke a day?';

  @override
  String get onbPerDay => 'per day';

  @override
  String get onbPriceTitle => 'How much does a pack cost?';

  @override
  String get onbPriceSubtitle =>
      'This is how we calculate how much money you\'ll save.';

  @override
  String get onbPackPrice => 'Pack price';

  @override
  String get onbCigsPerPack => 'cigarettes per pack';

  @override
  String get onbYearsTitle => 'How many years have you smoked?';

  @override
  String get onbYears => 'years';

  @override
  String get onbTriggersTitle => 'When are cravings strongest?';

  @override
  String get onbTriggersSubtitle =>
      'We\'ll send support before these moments. Pick everything that fits.';

  @override
  String get onbMotivationTitle => 'Why do you want to quit?';

  @override
  String get onbMotivationSubtitle =>
      'We\'ll show this when it gets hard. Your own words work best.';

  @override
  String get onbOwnWords => 'In your own words';

  @override
  String get onbOptional => 'Optional';

  @override
  String get onbModeTitle => 'How will we quit?';

  @override
  String get onbModeCold => 'Cold turkey';

  @override
  String get onbModeColdSub => 'No cigarettes at all from the chosen date';

  @override
  String get onbModeGradual => 'Gradually';

  @override
  String get onbModeGradualSub => 'Fewer every week until we reach zero';

  @override
  String get onbStartDate => 'Start date';

  @override
  String get onbDone => 'Done';

  @override
  String get onbSummaryTitle => 'Your plan is ready';

  @override
  String get onbSumStart => 'Start';

  @override
  String get onbSumMode => 'Method';

  @override
  String get onbSumByWeek => 'Daily limit by week';

  @override
  String get onbSumMonth => 'You\'ll save in a month';

  @override
  String get onbSumYear => 'You\'ll save in a year';

  @override
  String get onbSumReason => 'Your reason';

  @override
  String get onbAdvice => 'Tip';

  @override
  String get onbDoctor =>
      'With this much smoking history, it\'s worth discussing nicotine replacement therapy with a doctor. It improves your chances of success.';

  @override
  String get trigCoffee => 'Coffee';

  @override
  String get trigStress => 'Stress';

  @override
  String get trigAlcohol => 'Alcohol';

  @override
  String get trigAfterMeal => 'After a meal';

  @override
  String get trigWorkBreak => 'Work break';

  @override
  String get trigCompany => 'Company';

  @override
  String get trigBoredom => 'Boredom';

  @override
  String get motHealth => 'Health';

  @override
  String get motFamily => 'Family';

  @override
  String get motMoney => 'Money';

  @override
  String get motSport => 'Sport';

  @override
  String get motPregnancy => 'Pregnancy';

  @override
  String get motFreedom => 'Freedom from addiction';

  @override
  String get helperLink => 'I want to help someone quit';

  @override
  String get helperTitle => 'Help someone quit';

  @override
  String get helperIntro =>
      'Pressure and guilt rarely work. Facts, patience and your support do. Start with the numbers: they\'re the easiest thing to talk about calmly.';

  @override
  String get helperCalcHeader => 'What the cigarettes cost them';

  @override
  String get helperCigsPerDay => 'Cigarettes per day';

  @override
  String get helperPackPrice => 'Pack price';

  @override
  String get helperPerMonth => 'Per month';

  @override
  String get helperPerYear => 'Per year';

  @override
  String get helperPerTenYears => 'In 10 years';

  @override
  String get helperTalkHeader => 'How to talk about it';

  @override
  String get helperDo1 => 'Ask why they smoke and listen without judging.';

  @override
  String get helperDo2 => 'Say you care about them, not that smoking is bad.';

  @override
  String get helperDo3 =>
      'Offer concrete help: walk together, be the person they can call.';

  @override
  String get helperDo4 => 'Celebrate every smoke-free day, however small.';

  @override
  String get helperDont1 =>
      'Don\'t nag, shame or scare. It makes people smoke more.';

  @override
  String get helperDont2 =>
      'Don\'t take a slip as a failure. Most people need several tries.';

  @override
  String get helperDont3 => 'Don\'t hide their cigarettes or give ultimatums.';

  @override
  String get helperDoHeader => 'What works';

  @override
  String get helperDontHeader => 'What doesn\'t';

  @override
  String get helperShare => 'Send them the numbers';

  @override
  String get helperCardTitle => 'A card for them';

  @override
  String get helperCardCosts => 'Smoking costs';

  @override
  String get helperCardPerYear => 'a year';

  @override
  String get helperCardPerTenYears => 'in 10 years';

  @override
  String get helperCardCta => 'You can quit. It\'s easier together.';

  @override
  String get helperCardDownload => 'Get NoSmoke:';

  @override
  String helperShareText(String perYear, String perTenYears, String link) {
    return 'I did the math: smoking costs about $perYear a year, $perTenYears in 10 years. I\'m not judging. I just want you healthy, and I\'ll help however I can. NoSmoke helps with quitting: $link';
  }

  @override
  String get helperBack => 'Back';

  @override
  String get onbRemindersTitle => 'Reminders';

  @override
  String get onbRemindersBody =>
      'A morning boost, an evening check-in and a heads-up before your hardest hours. People who turn this on stay on track far more often.';

  @override
  String cigsUnit(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'cigarettes',
      one: 'cigarette',
    );
    return '$_temp0';
  }

  @override
  String daysUnit(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'days',
      one: 'day',
    );
    return '$_temp0';
  }

  @override
  String durDays(int d, String hms) {
    return '$d d $hms';
  }

  @override
  String get agoJustNow => 'just now';

  @override
  String agoMinutes(int n) {
    return '$n min ago';
  }

  @override
  String agoHours(int n) {
    return '$n h ago';
  }

  @override
  String get agoYesterday => 'yesterday';

  @override
  String get close => 'Close';

  @override
  String get cancel => 'Cancel';

  @override
  String get undo => 'Undo';

  @override
  String get save => 'Save';

  @override
  String get delete => 'Delete';

  @override
  String get done => 'Done';

  @override
  String get yourReason => 'Your reason';

  @override
  String get support => 'Support';

  @override
  String get progToday => 'Today';

  @override
  String progMoreMessages(int n) {
    return 'And $n more messages';
  }

  @override
  String get progMessageFromLoved => 'Message from someone close';

  @override
  String get progWeeklyTitle => 'Weekly summary';

  @override
  String get progWeeklySub => 'Wins, triggers, savings';

  @override
  String progMaintenance(String title) {
    return 'Maintenance mode · $title';
  }

  @override
  String get progSmokedOne => 'Log a cigarette';

  @override
  String get goalHeader => 'Goal';

  @override
  String get goalSet => 'Set a goal';

  @override
  String get goalSetSub =>
      'What are you saving for? The money will feel closer';

  @override
  String goalReached(String amount) {
    return 'Goal reached! $amount saved.';
  }

  @override
  String goalProgress(String saved, String target) {
    return '$saved of $target';
  }

  @override
  String goalDaysLeft(int n, String unit) {
    return ' · about $n $unit left';
  }

  @override
  String get sosButton => 'I want to smoke — help';

  @override
  String get progBeforeStart => 'Until start';

  @override
  String progStartOn(String date) {
    return 'Start: $date';
  }

  @override
  String get progSmokeFree => 'Smoke-free';

  @override
  String progDay(int n) {
    return 'Program day: $n';
  }

  @override
  String progRelapses(int n) {
    return ' · slips: $n';
  }

  @override
  String get progLimitToday => 'Today\'s limit';

  @override
  String progDayQuitOn(int n, String date) {
    return 'Program day: $n. You quit completely on $date.';
  }

  @override
  String get dayClean => 'no slips';

  @override
  String get dayRelapse => 'slip';

  @override
  String get dayNotStarted => 'before start';

  @override
  String durDH(int d, int h) {
    return '${d}d ${h}h';
  }

  @override
  String durHM(int h, int m) {
    return '${h}h ${m}m';
  }

  @override
  String get statSaved => 'Saved';

  @override
  String get statAvoided => 'Not smoked';

  @override
  String get statLife => 'Life regained';

  @override
  String get progAllMilestones => 'All health milestones passed';

  @override
  String progNextMilestone(String title) {
    return 'Next milestone · $title';
  }

  @override
  String get sosTip1 => 'Drink a glass of cold water in small sips';

  @override
  String get sosTip2 => 'Take a walk or do 10 squats';

  @override
  String get sosTip3 => 'Chew gum or a carrot';

  @override
  String get sosTip4 => 'Wash your face with cold water';

  @override
  String get sosTip5 => 'Text a friend or someone close';

  @override
  String get sosFallbackWhy => 'You\'ve come a long way. Don\'t give up now.';

  @override
  String get sosPhoneFail => 'Couldn\'t open the phone';

  @override
  String get sosOvercameSnack => 'Well done! Another craving behind you.';

  @override
  String get sosTitle => 'The craving will pass';

  @override
  String get sosTimeDone => 'Five minutes passed';

  @override
  String get sosTimeLeft => 'Remaining';

  @override
  String get sosWeakened => 'The craving should fade. You did it.';

  @override
  String get sosLasts =>
      'A craving usually lasts 3–5 minutes. Just ride it out.';

  @override
  String get sosInhale => 'Inhale…';

  @override
  String get sosExhale => 'Exhale…';

  @override
  String get sosDistract => 'What to do instead';

  @override
  String get sosWhatTriggered => 'What triggered it?';

  @override
  String get sosWhatHelped => 'What helped?';

  @override
  String get sosCallFriend => 'Call a friend';

  @override
  String sosCallName(String name) {
    return 'Call: $name';
  }

  @override
  String get sosOvercame => 'The craving passed';

  @override
  String get sosSmokedAnyway => 'I smoked anyway';

  @override
  String get coWater => 'Water';

  @override
  String get coWalk => 'Walk';

  @override
  String get coBreath => 'Breathing';

  @override
  String get coGum => 'Gum';

  @override
  String get coCall => 'Called a friend';

  @override
  String get coSquats => 'Squats';

  @override
  String get coWash => 'Washing face';

  @override
  String get setTitle => 'Settings';

  @override
  String get setByPlan => 'By plan';

  @override
  String get setReminders => 'Reminders';

  @override
  String get setRemindersSub =>
      'Morning motivation, evening check-in and a warning before risky times';

  @override
  String get setNoPermission =>
      'No notification permission. Allow it in system settings.';

  @override
  String get setPlan => 'Plan';

  @override
  String get setStartDate => 'Start date';

  @override
  String get setMode => 'Method';

  @override
  String get setLimit => 'Daily limit';

  @override
  String get setLimitPlan => 'Currently by plan';

  @override
  String get setLimitCustom => 'Set by you';

  @override
  String get setCurrency => 'Currency';

  @override
  String get setCurrencyNone => 'Not set';

  @override
  String get setCommunity => 'Community and AI';

  @override
  String get setServerFooter =>
      'The server is needed for the feed and close ones. Connection is anonymous: the app gets a random nickname.';

  @override
  String get setServer => 'Server';

  @override
  String setConnectedAs(String nick) {
    return 'Connected as $nick';
  }

  @override
  String get setNotConnected => 'Not connected';

  @override
  String get setDisconnect => 'Disconnect and delete my data';

  @override
  String get setDisconnectSub =>
      'Posts, links and summary will be deleted from the server';

  @override
  String get setDisconnectQ => 'Disconnect the server?';

  @override
  String get setDisconnectMsg => 'Your data on the server will be deleted.';

  @override
  String get setSubscription => 'Subscription';

  @override
  String get setSubActive => 'Active';

  @override
  String get setSubFeatures => 'Weekly summary, widgets';

  @override
  String get setData => 'Data';

  @override
  String get setReset => 'Start over';

  @override
  String get setResetSub => 'Deletes your profile, diary and slips';

  @override
  String get setResetQ => 'Start over?';

  @override
  String get setResetMsg => 'All data will be deleted.';

  @override
  String get setFriend => 'Friend to call in SOS';

  @override
  String get setFriendNone => 'Not set';

  @override
  String get setRemoveContact => 'Remove contact';

  @override
  String get curTitle => 'Currency';

  @override
  String get friendTitle => 'Who to call in a hard moment?';

  @override
  String get friendName => 'Name';

  @override
  String get friendPhone => 'Phone';

  @override
  String get friendBadPhone => 'Enter a valid number';

  @override
  String get friendFromContacts => 'Choose from contacts';

  @override
  String relMsg(int days, String money) {
    return 'It\'s part of the journey. You\'re $days days into the program and saved $money. Keep going!';
  }

  @override
  String get relTitle => 'It happens. It\'s not the end';

  @override
  String get relBody =>
      'A slip doesn\'t reset your progress. Your days, money and achievements stay with you. What matters is understanding what went wrong and moving on.';

  @override
  String get relHowMany => 'How many cigarettes did you smoke?';

  @override
  String get relTrigger => 'What triggered it?';

  @override
  String get relSave => 'Log it and continue';

  @override
  String get goalNew => 'New goal';

  @override
  String get goalSheetSub => 'What do you want to spend the saved money on?';

  @override
  String get goalName => 'Name';

  @override
  String get goalNameHint => 'For example, sneakers';

  @override
  String get goalAmount => 'Amount';

  @override
  String goalAmountCur(String cur) {
    return 'Amount, $cur';
  }

  @override
  String get goalDelete => 'Delete goal';

  @override
  String get diaryTitle => 'Diary';

  @override
  String get diaryAdd => 'Add entry';

  @override
  String diaryEntries(int n) {
    return 'Entries · $n';
  }

  @override
  String get diaryNoTrigger => 'No trigger';

  @override
  String diaryStrength(int n) {
    return ' · strength $n/5';
  }

  @override
  String diaryHelped(String what) {
    return ' · helped: $what';
  }

  @override
  String get diaryEmptyTitle => 'Nothing here yet';

  @override
  String get diaryEmptyBody =>
      'No entries yet. Note the moments when you crave a cigarette and the app will find your triggers.';

  @override
  String get diaryNeedMore =>
      'Add a couple more entries and your patterns will appear here.';

  @override
  String diaryMostOften(String trigger) {
    return 'Cravings are strongest with: $trigger.';
  }

  @override
  String diaryPeak(String hour) {
    return 'Craving peak is around $hour:00. We\'ll send a reminder then.';
  }

  @override
  String get diaryPatterns => 'Your patterns';

  @override
  String get diaryNewEntry => 'New entry';

  @override
  String get diaryIntensity => 'Craving strength';

  @override
  String get diaryNote => 'Note';

  @override
  String get riskTitle => 'Risky time ahead';

  @override
  String get riskUsually => 'You usually crave a cigarette around this time.';

  @override
  String riskUsuallyTrigger(String trigger) {
    return 'You usually crave a cigarette around this time ($trigger).';
  }

  @override
  String riskHelped(String what) {
    return 'Last time this helped: $what.';
  }

  @override
  String get riskPlan => 'Get a plan ready.';

  @override
  String get healthTitle => 'Health';

  @override
  String get healthTabTimeline => 'Timeline';

  @override
  String get healthTabAchievements => 'Achievements';

  @override
  String get healthTabMetrics => 'Metrics';

  @override
  String get healthTimelineLater => 'The timeline starts when you fully quit.';

  @override
  String healthUnlocked(int n, int total) {
    return 'Unlocked $n of $total';
  }

  @override
  String get hm1t => '20 minutes';

  @override
  String get hm1d => 'Heart rate and blood pressure return to normal.';

  @override
  String get hm2t => '8 hours';

  @override
  String get hm2d =>
      'Carbon monoxide in your blood drops and oxygen levels rise.';

  @override
  String get hm3t => '24 hours';

  @override
  String get hm3d => 'The risk of a heart attack starts to fall.';

  @override
  String get hm4t => '48 hours';

  @override
  String get hm4d =>
      'Smell and taste noticeably improve, nicotine leaves your body.';

  @override
  String get hm5t => '72 hours';

  @override
  String get hm5d => 'Breathing gets easier as your bronchi relax.';

  @override
  String get hm6t => '2 weeks';

  @override
  String get hm6d => 'Circulation improves, walking and exercise get easier.';

  @override
  String get hm7t => '1 month';

  @override
  String get hm7d =>
      'Coughing and shortness of breath ease, your lungs begin to clear.';

  @override
  String get hm8t => '3 months';

  @override
  String get hm8d => 'Lung function noticeably improves.';

  @override
  String get hm9t => '1 year';

  @override
  String get hm9d =>
      'The risk of coronary heart disease is half that of a smoker.';

  @override
  String get hdPlusTitle => 'Health metrics in NoSmoke+';

  @override
  String get hdPlusBody =>
      'See how your resting heart rate and activity changed after quitting.';

  @override
  String get learnMore => 'Learn more';

  @override
  String get hdRealTitle => 'We\'ll show real progress';

  @override
  String get hdRealBody =>
      'Connect Apple Health or Health Connect: we only read resting heart rate and steps and compare the period before quitting with the last two weeks. Data stays on your device.';

  @override
  String get hdDenied =>
      'Access not granted. Allow reading in your health settings.';

  @override
  String get hdUnavailable => 'Health data isn\'t available on this device.';

  @override
  String get hdConnect => 'Connect health data';

  @override
  String get hdTooLittle =>
      'Not enough data yet. We need at least 3 days of heart rate or steps after quitting.';

  @override
  String get hdLast2Weeks => 'Last 2 weeks';

  @override
  String get hdFooter =>
      'Compared with the two weeks before quitting. This is not a medical assessment.';

  @override
  String get hdRestingHr => 'Resting heart rate';

  @override
  String get hdBpm => 'bpm';

  @override
  String get hdSteps => 'Steps per day';

  @override
  String hdDelta(String sign, int value, String unit) {
    return '$sign$value$unit vs. before quitting';
  }

  @override
  String get achSeed => 'Seed';

  @override
  String get achSprout => 'Sprout';

  @override
  String get achShoot => 'Shoot';

  @override
  String get achBud => 'Bud';

  @override
  String get achBloom => 'Bloom';

  @override
  String get achTree => 'Strong tree';

  @override
  String get achCrown => 'Golden crown';

  @override
  String get achBreath => 'First breath';

  @override
  String get achAir => 'Clean air';

  @override
  String get achLungs => 'Full lungs';

  @override
  String achDaysTitle(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days',
      one: '$n day',
    );
    return '$_temp0';
  }

  @override
  String achDaysDesc(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days',
      one: '$n day',
    );
    return '$_temp0 smoke-free';
  }

  @override
  String achCigsTitle(int n) {
    return '$n cigarettes';
  }

  @override
  String achCigsDesc(int n) {
    return '$n cigarettes not smoked';
  }

  @override
  String achPillDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n DAYS',
      one: '$n DAY',
    );
    return '$_temp0';
  }

  @override
  String achPillCigs(int n) {
    return '$n PCS';
  }

  @override
  String achProgDays(int cur, int val) {
    return 'Best streak: $cur of $val days';
  }

  @override
  String achProgCigs(int cur, int val) {
    return '$cur of $val cigarettes';
  }

  @override
  String get achNew => 'NEW ACHIEVEMENT';

  @override
  String get achGreat => 'Great!';

  @override
  String get wd1 => 'Monday';

  @override
  String get wd2 => 'Tuesday';

  @override
  String get wd3 => 'Wednesday';

  @override
  String get wd4 => 'Thursday';

  @override
  String get wd5 => 'Friday';

  @override
  String get wd6 => 'Saturday';

  @override
  String get wd7 => 'Sunday';

  @override
  String get weekLetters => 'Mo,Tu,We,Th,Fr,Sa,Su';

  @override
  String get wrAdviceRelapse =>
      'A slip this week is not a failure. Write down what triggered it and prepare a replacement for that moment.';

  @override
  String get wrAdviceNoHelper => 'Think of something to replace that moment.';

  @override
  String wrAdviceHelper(String what) {
    return 'What helped in such moments: $what.';
  }

  @override
  String wrAdviceTrigger(String trigger, String helper) {
    return 'Your main trigger this week is $trigger. $helper';
  }

  @override
  String get wrAdviceCalm =>
      'A calm week. Keep it up. If the craving returns, note it in the diary.';

  @override
  String get wrAdviceTrack =>
      'Note what triggers your cravings: in a couple of weeks the app will show your patterns.';

  @override
  String get wrShareTitle => 'My smoke-free week:';

  @override
  String wrShareClean(int n, int total) {
    return 'Days without slips: $n of $total';
  }

  @override
  String wrShareAvoided(int n) {
    return 'Not smoked: $n';
  }

  @override
  String wrShareSaved(String amount) {
    return 'Saved: $amount';
  }

  @override
  String wrShareCravings(int n, int total) {
    return 'Cravings overcome: $n of $total';
  }

  @override
  String get wrTitle => 'Weekly summary';

  @override
  String wrOf(int n) {
    return ' of $n';
  }

  @override
  String get wrCleanDays => 'Days without slips';

  @override
  String get wrAvoided => 'Not smoked';

  @override
  String get wrSaved => 'Saved';

  @override
  String get wrCravings => 'Cravings overcome';

  @override
  String wrOfPair(int n, int total) {
    return '$n of $total';
  }

  @override
  String get wrRelapses => 'Slips';

  @override
  String get wrHardestDay => 'Hardest day';

  @override
  String get wrTopTrigger => 'Main trigger';

  @override
  String get wrTopHelper => 'What helped most';

  @override
  String get wrNextWeek => 'For next week';

  @override
  String get wrShareBtn => 'Share summary';

  @override
  String get chUnitDays => 'days';

  @override
  String get chUnitTimes => 'times';

  @override
  String get ch1t => 'A week without slips';

  @override
  String get ch1d => '7 days in a row without slips';

  @override
  String get ch2t => 'Two weeks without slips';

  @override
  String get ch2d => '14 days in a row without slips';

  @override
  String get ch3t => 'A month without slips';

  @override
  String get ch3d => '30 days in a row without slips';

  @override
  String get ch4t => '10 cravings beaten';

  @override
  String get ch4d => 'Log 10 times in the diary that you made it';

  @override
  String get ch5t => '30 cravings beaten';

  @override
  String get ch5d => 'Log 30 times in the diary that you made it';

  @override
  String get chHeader => 'Challenges';

  @override
  String get chDone => 'Completed!';

  @override
  String chProgress(int n, int goal, String unit) {
    return '$n of $goal $unit';
  }

  @override
  String get chAccept => 'Accept challenge';

  @override
  String get chRestart => 'Start over';

  @override
  String get chLeave => 'Leave';

  @override
  String get remMorningTitle => 'Good morning!';

  @override
  String get remMorningBody => 'Another smoke-free day. You\'ve got this.';

  @override
  String remMorningWhy(String why) {
    return 'Your reason: $why. You\'ll make it today.';
  }

  @override
  String get remEveningTitle => 'How was your day?';

  @override
  String get remEveningBody =>
      'Note whether you had a craving. It takes half a minute.';

  @override
  String get remWeeklyTitle => 'Your weekly summary is ready';

  @override
  String get remWeeklyBody =>
      'See how your week went: wins, triggers and savings.';

  @override
  String get notifChannel => 'Daily support';

  @override
  String get notifChannelDesc => 'Reminders and support in hard moments';

  @override
  String get mt1t => 'Stress is the main risk';

  @override
  String get mt1b =>
      'After 3 months, slips most often happen because of stress. Have 2–3 safe ways to unwind: a walk, breathing, a call.';

  @override
  String get mt2t => 'Not \"just one for the taste\"';

  @override
  String get mt2b =>
      'One cigarette almost always brings the habit back. The decision \"I don\'t smoke\" is easier than \"how much is too much\".';

  @override
  String get mt3t => 'Keep health milestones in sight';

  @override
  String get mt3b =>
      'Open the Health section once a week: visible progress sustains motivation better than willpower.';

  @override
  String get mt4t => 'Keep moving';

  @override
  String get mt4b =>
      'Regular activity reduces cravings and helps avoid weight gain, a common reason for going back to smoking.';

  @override
  String get pfWeekly => 'Weekly summary';

  @override
  String get pfWidgets => 'Widgets and Apple Watch';

  @override
  String get pfHealth => 'Health metrics';

  @override
  String get pwTitle => 'More support when you need it';

  @override
  String get pwFreeForever =>
      'SOS, the counter, the diary and reminders stay free forever.';

  @override
  String pwFeatureIncluded(String feature) {
    return '\"$feature\" is part of the subscription. SOS, the counter, the diary and reminders stay free.';
  }

  @override
  String get pwIncluded => 'What\'s included';

  @override
  String get pwStoreDown =>
      'The store is unavailable right now. Try again later.';

  @override
  String get pwRestore => 'Restore purchases';

  @override
  String get pwPending =>
      'Payment is waiting for confirmation. NoSmoke+ turns on as soon as it goes through.';

  @override
  String get pwBuyFailed => 'The purchase did not go through. Try again later.';

  @override
  String get pwRestoreNone => 'No active subscription found for this account.';

  @override
  String get wgSoon => 'Starting soon';

  @override
  String wgSaved(String amount) {
    return 'Saved: $amount';
  }

  @override
  String wgDays(int n) {
    return 'Days in the program: $n';
  }

  @override
  String get cmAsk => 'Ask for support';

  @override
  String get cmAskBody =>
      'Share your progress with friends and family. Their support helps you stay on track.';

  @override
  String get cmShareProgress => 'Share my progress';

  @override
  String get cmTips => 'Tips';

  @override
  String get cmLovedTitle => 'Close ones';

  @override
  String get cmLovedBody =>
      'Invite someone close: they\'ll see your smoke-free days and can send encouragement. Or become a supporter for a friend. This needs a server.';

  @override
  String cmSosAt(String nick, String when) {
    return '$nick pressed SOS $when';
  }

  @override
  String get cmSosBody => 'A good time to send a few warm words.';

  @override
  String get cmMyLoved => 'My close ones';

  @override
  String get cmPrivacy =>
      'Close ones only see smoke-free days and days in the program. Money, slips and the diary are not shared.';

  @override
  String get cmNoOne => 'No one yet. Invite someone with a code.';

  @override
  String cmSince(String date) {
    return 'Since $date';
  }

  @override
  String cmDisconnect(String nick) {
    return 'Disconnect $nick';
  }

  @override
  String get cmInvite => 'Invite someone close';

  @override
  String get cmISupport => 'I support';

  @override
  String cmFriendStats(String free, String prog) {
    return '$free smoke-free · $prog in the program';
  }

  @override
  String get cmCheer => 'Cheer on';

  @override
  String get cmEnterCode => 'Enter a friend\'s code';

  @override
  String get cmInviteCode => 'Invite code';

  @override
  String get cmInviteCodeSub => 'Valid for 7 days and works for one person.';

  @override
  String get cmSendCode => 'Send code';

  @override
  String cmInviteText(String code) {
    return 'I\'m quitting smoking and asking you to support me. Install NoSmoke, open \"Community → Support → Enter a friend\'s code\" and enter the code: $code';
  }

  @override
  String cmNowSupporting(String nick) {
    return 'You\'re now supporting: $nick';
  }

  @override
  String get cmFriendCode => 'Friend\'s code';

  @override
  String get cmFriendCodeSub => 'Enter the 6 characters from the invitation.';

  @override
  String get cmConnect => 'Connect';

  @override
  String get cmSent => 'Message sent';

  @override
  String cmCheerTitle(String nick) {
    return 'Cheer on: $nick';
  }

  @override
  String cmDaysFree(String n) {
    return '$n smoke-free';
  }

  @override
  String get cmOrWrite => 'OR WRITE YOUR OWN';

  @override
  String get cmSend => 'Send';

  @override
  String get cmFeedTitle => 'Community feed';

  @override
  String get cmFeedBody =>
      'People here share wins anonymously and support each other. The feed works through a server: connect it and it will appear.';

  @override
  String cmYouAre(String nick) {
    return 'You: $nick';
  }

  @override
  String get cmWrite => 'Write';

  @override
  String get cmRules =>
      'Anonymous. No links or insults. Violations can be hidden with a report.';

  @override
  String get retry2 => 'Try again';

  @override
  String get cmQuiet =>
      'Quiet so far. Be the first: share how your day is going.';

  @override
  String get cmFeed => 'Feed';

  @override
  String get cmPostActions => 'Post actions';

  @override
  String get cmReport => 'Report';

  @override
  String get cmNewPost => 'New post';

  @override
  String get cmNewPostSub =>
      'Everyone will see it. Don\'t write personal data.';

  @override
  String get cmPostHint => 'How is your smoke-free day going?';

  @override
  String get cmPublish => 'Publish';

  @override
  String get cmComments => 'Comments';

  @override
  String get cmNoComments => 'No comments yet.';

  @override
  String get cmCommentHint => 'Write a kind word';

  @override
  String get cmTitle => 'Community';

  @override
  String get cmTabChallenges => 'Rewards';

  @override
  String get cmTabFeed => 'Feed';

  @override
  String get cmTabSupport => 'Support';

  @override
  String get cmConnectServer => 'Connect server';

  @override
  String get tip1t => 'Cravings pass on their own';

  @override
  String get tip1b =>
      'A sharp craving lasts 3–5 minutes. Wait it out: drink water, breathe, keep your hands busy. The SOS button on the home screen will help.';

  @override
  String get tip2t => 'Tell the people close to you';

  @override
  String get tip2b =>
      'People who share their plan with friends or family are more likely to see it through. Share your progress and ask for support.';

  @override
  String get tip3t => 'Know your triggers';

  @override
  String get tip3b =>
      'Coffee, stress, alcohol, smoke breaks with company. Keep the diary and the app will show when risky times are coming.';

  @override
  String get tip4t => 'Replace the ritual';

  @override
  String get tip4b =>
      'The habit lives on ritual. Where you\'d smoke, do something else: a walk, tea, a few breaths by the window.';

  @override
  String get tip5t => 'A slip is not a failure';

  @override
  String get tip5b =>
      'Most people don\'t quit on the first try. Log the slip, understand the cause and keep going. Your progress is not reset.';

  @override
  String get tip6t => 'Talk to a doctor';

  @override
  String get tip6b =>
      'Nicotine replacement therapy and a doctor\'s advice noticeably improve your chances, especially after many years of smoking.';

  @override
  String get shSoon =>
      'I\'ve decided to quit smoking and I\'m starting soon. Support me!';

  @override
  String shDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days',
      one: '$n day',
    );
    return 'I haven\'t smoked for $_temp0!';
  }

  @override
  String shOnWay(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days',
      one: '$n day',
    );
    return 'I\'m quitting smoking and I\'m already $_temp0 into the journey!';
  }

  @override
  String shStats(int n, String amount) {
    return 'Cigarettes not smoked: $n, saved: $amount.';
  }

  @override
  String get shAsk => 'Support me, it matters to me.';

  @override
  String get anon => 'Anonymous';

  @override
  String get cheer1 => 'You\'re doing great!';

  @override
  String get cheer2 => 'I believe in you';

  @override
  String get cheer3 => 'I\'m proud of you';

  @override
  String get cheer4 => 'Hang in there, the craving will pass';

  @override
  String get cheer5 => 'Call me if it\'s hard';

  @override
  String get errInvalidCode => 'Code not found or already used.';

  @override
  String get errExpired => 'The code has expired. Ask for a new one.';

  @override
  String get errOwnCode => 'That\'s your own code.';

  @override
  String get errAlreadyLinked => 'You\'re already connected.';

  @override
  String get errTooManySupporters =>
      'This person already has the maximum number of supporters.';

  @override
  String get errRateLimited => 'Too often. Wait a moment.';

  @override
  String get errNetwork => 'No connection to the server.';

  @override
  String get errGeneric => 'Something went wrong. Try again.';

  @override
  String get errEmpty => 'Write at least a few words.';

  @override
  String get errTooLong => 'Too long, shorten the text.';

  @override
  String get errLinks => 'Links are not allowed in messages.';

  @override
  String get errInappropriate => 'The message breaks community rules.';

  @override
  String get srvBadUrl => 'Invalid server address.';

  @override
  String get srvNetwork => 'Couldn\'t reach the server.';

  @override
  String get srvError => 'The server returned an error.';

  @override
  String get srvTitle => 'Community server';

  @override
  String get srvBody =>
      'Needed for the feed and close ones. The connection is anonymous.';

  @override
  String get srvHint => 'https://server-address';

  @override
  String get srvConnect => 'Connect';

  @override
  String get shCardTitle => 'Your progress';

  @override
  String get shCardSend => 'Share';

  @override
  String get shCardCaption => 'Every smoke-free day counts. #NoSmoke';

  @override
  String get shCardRow => 'Share a progress card';

  @override
  String get shCardRowSub => 'A picture for your story or chat';

  @override
  String get setPrivacy => 'Privacy';

  @override
  String get setAnalytics => 'Anonymous usage statistics';

  @override
  String get setAnalyticsSub =>
      'Helps us improve the app: which steps people drop off at, whether SOS helps. No names, no diary, no health data.';

  @override
  String get pwLegal =>
      'Subscription renews automatically at the price shown until you cancel it at least 24 hours before the end of the period. Payment is charged to your store account. You can manage or cancel it in your store account settings.';

  @override
  String get pwTerms => 'Terms of use';

  @override
  String get pwPrivacyPolicy => 'Privacy policy';

  @override
  String get setPrivacyPolicy => 'Privacy policy';

  @override
  String get curSearch => 'Name or code';

  @override
  String get curSuggested => 'Suggested';

  @override
  String get curAll => 'All currencies';

  @override
  String curUse(String value) {
    return 'Use «$value»';
  }

  @override
  String get curCustomHint =>
      'Not in the list? Type its symbol or code, up to 5 characters.';

  @override
  String get curCustomName => 'Your currency';

  @override
  String get curNothing =>
      'Nothing found. Use a shorter symbol or code, up to 5 characters.';

  @override
  String get curChoose => 'Currency';

  @override
  String spanDHM(int d, int h, String m) {
    return '${d}d ${h}h ${m}m';
  }

  @override
  String spanHM(int h, String m) {
    return '${h}h ${m}m';
  }

  @override
  String get today => 'Today';

  @override
  String get yesterday => 'Yesterday';

  @override
  String progStreakNow(String span) {
    return 'Current streak: $span';
  }

  @override
  String progBest(int n, String unit) {
    return ' · best streak: $n $unit';
  }

  @override
  String get onbPriceNeeded => 'Enter the pack price and currency to continue';

  @override
  String sosPassesIn(String time) {
    return 'The craving will ease in $time';
  }

  @override
  String get sosLogTitle => 'The craving has passed';

  @override
  String get sosLogBody =>
      'Note what triggered it and what helped. This is how the app finds your patterns.';

  @override
  String get setCigsPerDay => 'Cigarettes a day';

  @override
  String get setPackPrice => 'Pack price';

  @override
  String get setCigsPerPack => 'Cigarettes per pack';

  @override
  String get setPlanFooter =>
      'Changes recalculate savings and health milestones.';

  @override
  String healthReachedOn(String date) {
    return 'Reached $date';
  }

  @override
  String get onbProp1 => 'Help the moment a craving hits: SOS and breathing';

  @override
  String get onbProp2 => 'How much money and health you get back';

  @override
  String get onbProp3 => 'Everything stays on your phone';

  @override
  String get onbOwnWordsHint =>
      'For example: I want to run in the morning without gasping';

  @override
  String get onbCostNow => 'Right now cigarettes cost you';

  @override
  String onbPerMonth(String amount) {
    return '$amount a month';
  }

  @override
  String get tomorrow => 'Tomorrow';

  @override
  String get onbOtherDate => 'Pick a date';

  @override
  String onbSchedule(String schedule) {
    return 'Daily limit by week: $schedule';
  }

  @override
  String get onbYearSaved => 'You\'ll save in a year';

  @override
  String onbFirstWin(String time) {
    return 'First win in $time';
  }

  @override
  String get onbStartWhen => 'When do we start?';

  @override
  String yearsUnit(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'years',
      one: 'year',
    );
    return '$_temp0';
  }

  @override
  String get stepLess => 'Less';

  @override
  String get stepMore => 'More';

  @override
  String get wrCardCaption => 'My smoke-free week. #NoSmoke';

  @override
  String get pfCraving => 'Detailed craving insights';

  @override
  String get caRow => 'Detailed insights';

  @override
  String get caRowSub => 'When cravings hit hardest and what helps you';

  @override
  String get caTitle => 'Craving insights';

  @override
  String caNeedMore(int n) {
    return 'Log $n more and you\'ll see a map of your risky hours and what works for you.';
  }

  @override
  String get caCravings => 'Cravings logged';

  @override
  String get caPassed => 'Got through';

  @override
  String get caMap => 'When cravings hit';

  @override
  String get caNight => 'Night';

  @override
  String get caMorning => 'Morning';

  @override
  String get caDay => 'Day';

  @override
  String get caEvening => 'Evening';

  @override
  String caRiskiest(String when) {
    return 'Riskiest time: $when. Plan something for that time in advance.';
  }

  @override
  String get caMapEmpty =>
      'No clear risky time yet: cravings are spread evenly.';

  @override
  String get caTriggers => 'Triggers';

  @override
  String caTriggerSub(int n, int pct, String s) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n times',
      one: '$n time',
    );
    return '$_temp0 · got through $pct% · strength $s';
  }

  @override
  String caHardest(String trigger) {
    return '“$trigger” is your toughest trigger. Decide in advance what you\'ll do instead of smoking.';
  }

  @override
  String get caHelpers => 'What helps you';

  @override
  String caHelperTimes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n times',
      one: '$n time',
    );
    return '$_temp0';
  }

  @override
  String get caNoHelpers =>
      'After SOS, note what helped and your personal recipe will appear here.';

  @override
  String get caTrend => 'Trend';

  @override
  String get caThisWeek => 'Last 7 days';

  @override
  String get caLastWeek => 'The 7 days before';

  @override
  String caWeekValue(int n, String s) {
    return '$n · strength $s';
  }

  @override
  String get caTrendDown =>
      'Fewer cravings. That\'s how it should go: each week gets easier.';

  @override
  String get caTrendUp =>
      'More cravings. Stress or holidays can do that: check which trigger grew.';

  @override
  String get caTrendSame => 'Cravings are holding steady.';

  @override
  String get pfPlans => 'If–then plans';

  @override
  String get plTitle => 'If–then plans';

  @override
  String get plRowSub => 'Decide in advance what you\'ll do instead of smoking';

  @override
  String get plIntro =>
      'Decide in advance what you\'ll do when a trigger hits. A ready plan almost runs itself: no need to think in the moment. We\'ll remind you of it before your risky hour.';

  @override
  String get plNone => 'No plan';

  @override
  String plIf(String trigger) {
    return 'If $trigger…';
  }

  @override
  String get plThen => '…then I\'ll';

  @override
  String get plOwn => 'In your own words';

  @override
  String get plOwnHint => 'E.g. step outside without a cigarette';

  @override
  String get plDelete => 'Delete plan';

  @override
  String plIfThen(String trigger, String action) {
    return 'If $trigger: $action';
  }

  @override
  String get plSosHeader => 'Your plan';

  @override
  String riskYourPlan(String action) {
    return 'Your plan: $action.';
  }

  @override
  String plCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n plans',
      one: '$n plan',
    );
    return '$_temp0';
  }

  @override
  String get pfGoals => 'Multiple savings goals';

  @override
  String get goalsTitle => 'My goals';

  @override
  String get goalsAll => 'All goals and purchases';

  @override
  String goalsAllSub(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n more goals in the queue',
      one: '$n more goal in the queue',
    );
    return '$_temp0';
  }

  @override
  String get goalsIntro =>
      'Savings fill your goals in order: the first one, then the next.';

  @override
  String get goalsQueue => 'Saving for';

  @override
  String get goalsAdd => 'New goal';

  @override
  String get goalsBought => 'Bought with your savings';

  @override
  String goalsBoughtOn(String amount, String date) {
    return '$amount · $date';
  }

  @override
  String goalsSpent(String amount) {
    return 'You\'ve already spent $amount on yourself instead of cigarettes.';
  }

  @override
  String goalsFree(String amount) {
    return 'Not assigned yet: $amount';
  }

  @override
  String get goalsEmpty =>
      'No goals yet. What do you want to spend your savings on?';

  @override
  String get goalBuy => 'Mark as bought';

  @override
  String get goalFirst => 'Save for this first';

  @override
  String get goalReachedBuy =>
      'Goal reached! Mark it as bought when you buy it.';

  @override
  String get pfVoice => 'Voice message to yourself';

  @override
  String get vcRow => 'A voice message to yourself';

  @override
  String get vcRowSub => 'Record it in a calm moment, play it when it\'s hard';

  @override
  String get vcTitle => 'Message to yourself';

  @override
  String get vcIntro =>
      'Record 30–60 seconds: why you\'re quitting and what you\'ll tell yourself when it\'s hard. It will be in SOS. Your own voice works better than anyone\'s advice.';

  @override
  String get vcRecord => 'Record';

  @override
  String get vcRerecord => 'Record again';

  @override
  String get vcStopRec => 'Stop recording';

  @override
  String vcRecording(String time) {
    return 'Recording · $time';
  }

  @override
  String vcMax(int n) {
    return 'Up to $n seconds.';
  }

  @override
  String vcListen(String time) {
    return 'Listen to yourself · $time';
  }

  @override
  String get vcStopPlay => 'Stop';

  @override
  String get vcDelete => 'Delete message';

  @override
  String vcRecordedOn(String date) {
    return 'Recorded: $date';
  }

  @override
  String get vcNoMic =>
      'No microphone access. Allow it in your phone settings: Settings → NoSmoke → Microphone.';

  @override
  String get pfSos => 'Breathing techniques and your own SOS tips';

  @override
  String get brCalm => 'Calm';

  @override
  String get brBox => 'Box';

  @override
  String get brRelax => '4-7-8';

  @override
  String get brHold => 'Hold';

  @override
  String get brCalmSub =>
      'In for 4 s, out for 6 s. A long exhale calms you down.';

  @override
  String get brBoxSub => 'In, hold, out, hold, 4 s each. Helps you focus.';

  @override
  String get brRelaxSub => 'In 4 s, hold 7 s, out 8 s. Helps you relax.';

  @override
  String get sosSetRow => 'SOS: breathing and your own tips';

  @override
  String get sosSetTitle => 'SOS settings';

  @override
  String get sosSetBreath => 'Breathing technique';

  @override
  String get sosSetTips => 'My tips';

  @override
  String get sosSetTipsFooter =>
      'They\'ll come first in “What to do instead”. What works for you?';

  @override
  String get sosSetTipHint => 'E.g. eat an apple';

  @override
  String get sosSetTipAdd => 'Add a tip';

  @override
  String get setPersonal => 'Make it yours';

  @override
  String get sosHealthRow => 'Log breathing to Health';

  @override
  String get sosHealthFooter =>
      'Time in SOS goes to Apple Health as Mindful Minutes if SOS was open for at least 30 seconds.';

  @override
  String get pfDoctor => 'Doctor report (PDF)';

  @override
  String get drRow => 'Report for your doctor (PDF)';

  @override
  String get drRowSub => 'History, slips, cravings and triggers for your visit';

  @override
  String get drTitle => 'Report for your doctor';

  @override
  String get drSubtitle => 'Quitting smoking summary';

  @override
  String drCreated(String date) {
    return 'Created: $date';
  }

  @override
  String get drBefore => 'Smoking before quitting';

  @override
  String get drYears => 'Years of smoking';

  @override
  String get drPerDay => 'Cigarettes per day';

  @override
  String get drMode => 'Way of quitting';

  @override
  String get drStart => 'Quit date';

  @override
  String get drProgress => 'Progress';

  @override
  String get drCleanDays => 'Smoke-free days';

  @override
  String get drStreak => 'Current smoke-free streak';

  @override
  String get drBest => 'Longest streak';

  @override
  String get drAvoided => 'Cigarettes not smoked';

  @override
  String get drSmokedWeek => 'Smoked by plan, daily average over 7 days';

  @override
  String get drRelapses => 'Slips';

  @override
  String get drRelTotal => 'Slips since the start';

  @override
  String drRelRecent(int n) {
    return 'Slips in the last $n days';
  }

  @override
  String drRelCigs(int n) {
    return 'Smoked in slips over $n days';
  }

  @override
  String get drRelLast => 'Last slip';

  @override
  String drCravings(int n) {
    return 'Cravings (last $n days)';
  }

  @override
  String get drCravCount => 'Cravings logged';

  @override
  String get drCravPassed => 'Got through without smoking';

  @override
  String get drCravStrength => 'Average strength (1–5)';

  @override
  String get drCravTriggers => 'Common triggers';

  @override
  String get drCravWhen => 'Cravings peak';

  @override
  String get drNote =>
      'Created by the NoSmoke app from the user\'s own logs. This is not a medical document.';

  @override
  String get drShareText => 'My quit-smoking report from NoSmoke';

  @override
  String get pfAppearance => 'App themes and icons';

  @override
  String get apRow => 'Appearance';

  @override
  String get apTitle => 'Appearance';

  @override
  String get apTheme => 'Color theme';

  @override
  String get apIcon => 'App icon';

  @override
  String get apPaper => 'Paper';

  @override
  String get apStone => 'Stone';

  @override
  String get apSage => 'Sage';

  @override
  String get apSky => 'Sky';

  @override
  String get apIconClassic => 'Classic';

  @override
  String get apIconGraphite => 'Graphite';

  @override
  String get apIconOcean => 'Ocean';

  @override
  String get apIconViolet => 'Violet';

  @override
  String get apFooter =>
      'The red SOS button and green success marks stay the same: they show what matters.';

  @override
  String get pfProgram => '30-day program';

  @override
  String get pgTitle => '30-day program';

  @override
  String pgDay(int n) {
    return 'Day $n of 30';
  }

  @override
  String get pgDone => 'Done';

  @override
  String get pgDoneMark => 'Completed';

  @override
  String pgOpensIn(int n, String unit) {
    return 'Opens in $n $unit';
  }

  @override
  String get pgAll => 'Full program';

  @override
  String pgProgress(int done) {
    return '$done of 30 completed';
  }

  @override
  String get pgFinished => 'Program complete! 30 days done.';

  @override
  String get pgBefore => 'The program starts on your first smoke-free day.';

  @override
  String get pg1T => 'A clean space';

  @override
  String get pg1B =>
      'Get rid of everything that reminds you of smoking: lighters, ashtrays, packs in pockets and the car.';

  @override
  String get pg2T => 'Keep water close';

  @override
  String get pg2B =>
      'Drink 8 glasses of water today. When a craving hits, take a few sips of cold water.';

  @override
  String get pg3T => 'The hardest days';

  @override
  String get pg3B =>
      'Days 2–3 are usually the hardest as nicotine leaves your body. At the first craving, open SOS and finish the breathing.';

  @override
  String get pg4T => 'A new ritual';

  @override
  String get pg4B =>
      'Which moment of the day is most tied to smoking? Invent a new ritual for it.';

  @override
  String get pg5T => 'Tell someone';

  @override
  String get pg5B =>
      'Tell one person you\'re quitting and ask them to support you when it\'s hard.';

  @override
  String get pg6T => 'Move';

  @override
  String get pg6B =>
      '10 minutes of brisk walking eases cravings. Take a walk instead of a smoke break today.';

  @override
  String get pg7T => 'One week';

  @override
  String get pg7B =>
      'A week done! See how much you\'ve saved and choose what to spend it on.';

  @override
  String get pg8T => 'Coffee, differently';

  @override
  String get pg8B =>
      'If coffee is a trigger, change the place, the mug or the time. Make coffee a different ritual.';

  @override
  String get pg9T => 'Sleep';

  @override
  String get pg9B =>
      'Quitting can disturb sleep. Go to bed at the same time and skip coffee after 3 pm.';

  @override
  String get pg10T => 'Stress';

  @override
  String get pg10B =>
      'A cigarette doesn\'t relieve stress, only nicotine withdrawal. When tense, try breathing instead.';

  @override
  String get pg11T => 'Snacks';

  @override
  String get pg11B =>
      'Your appetite may grow. Keep healthy snacks handy: nuts, carrots, apples.';

  @override
  String get pg12T => 'Alcohol';

  @override
  String get pg12B =>
      'In the first weeks alcohol greatly raises the risk of a slip. Plan how your next get-together will go.';

  @override
  String get pg13T => 'Craving diary';

  @override
  String get pg13B =>
      'Today, log every craving: what came before it and what helped.';

  @override
  String get pg14T => 'Two weeks';

  @override
  String get pg14B =>
      'Your circulation is improving. Take the stairs — notice a difference?';

  @override
  String get pg15T => 'The trap thought';

  @override
  String get pg15B =>
      '“Just one won\'t hurt” is the main trap. Write down in advance what you\'ll answer yourself.';

  @override
  String get pg16T => 'A reward';

  @override
  String get pg16B =>
      'Treat yourself to something with the money you\'ve saved.';

  @override
  String get pg17T => 'Busy hands';

  @override
  String get pg17B =>
      'Find something for your hands: a pen, a grip trainer, beads. Keep it where the pack used to be.';

  @override
  String get pg18T => 'Taste and smell';

  @override
  String get pg18B => 'Flavors are getting brighter. Try a new dish today.';

  @override
  String get pg19T => 'A short no';

  @override
  String get pg19B =>
      'Prepare a line for smoking friends: “Thanks, I don\'t smoke.” The shorter, the easier.';

  @override
  String get pg20T => 'A slip isn\'t failure';

  @override
  String get pg20B =>
      'If you slipped, look at what caused it and add an if–then plan for that situation.';

  @override
  String get pg21T => 'Three weeks';

  @override
  String get pg21B =>
      'The new habit is settling in. Think about what has changed since day one.';

  @override
  String get pg22T => 'Breathing before bed';

  @override
  String get pg22B =>
      'Try 4-7-8 before bed: in for 4 s, hold for 7 s, out for 8 s.';

  @override
  String get pg23T => 'Share your story';

  @override
  String get pg23B =>
      'Tell someone about your journey. It strengthens your own decision too.';

  @override
  String get pg24T => 'Against boredom';

  @override
  String get pg24B => 'Make a list of 5 things to do when you get bored.';

  @override
  String get pg25T => 'A year ahead';

  @override
  String get pg25B =>
      'Work out how much you\'ll save in a year and set a big goal.';

  @override
  String get pg26T => 'A new morning';

  @override
  String get pg26B =>
      'Design a smoke-free morning: a glass of water, a stretch, your favorite music.';

  @override
  String get pg27T => 'Lungs are clearing';

  @override
  String get pg27B =>
      'Coughing may increase as your lungs clear. Spend more time outdoors.';

  @override
  String get pg28T => 'A message to the future';

  @override
  String get pg28B =>
      'Record a voice message about who you\'ll be a year from now without cigarettes.';

  @override
  String get pg29T => 'Risky days';

  @override
  String get pg29B =>
      'Think about upcoming holidays and trips: what will help you not slip?';

  @override
  String get pg30T => 'One month!';

  @override
  String get pg30B =>
      'A month done, and it gets easier from here. Celebrate and keep going: the hardest part is behind you.';

  @override
  String get pgOpenDay => 'Open this day';

  @override
  String get wgSos => 'I want to smoke';

  @override
  String get laTitle => 'Craving eases in';

  @override
  String get pfCoach => 'Unlimited AI coach';

  @override
  String get coRow => 'AI coach';

  @override
  String get coRowSub => 'Answers when a craving hits or things get hard';

  @override
  String get coTitle => 'AI coach';

  @override
  String get coHello => 'What\'s going on right now?';

  @override
  String get coHelloSub => 'Pick a prompt or write in your own words.';

  @override
  String get coQuick1 => 'I want to smoke right now';

  @override
  String get coQuick2 => 'I slipped';

  @override
  String get coQuick3 => 'I\'m very stressed';

  @override
  String get coQuick4 => 'I can\'t sleep';

  @override
  String get coPlaceholder => 'Write what\'s happening';

  @override
  String get coSend => 'Send';

  @override
  String get coThinking => 'The coach is typing…';

  @override
  String get coNote => 'Answers come from AI, not a doctor.';

  @override
  String coLeft(int n) {
    return 'Free today: $n.';
  }

  @override
  String get coConsentTitle => 'Answer with AI?';

  @override
  String get coConsentBody =>
      'Your messages and a short summary (smoke-free days, slips, triggers, your reason; no name or contacts) go to the NoSmoke server and to Google Gemini to get a reply. Google may use them to improve its services, and Google staff may read them. Don\'t share names, addresses or anything you wouldn\'t want others to see.';

  @override
  String get coAllow => 'Allow';

  @override
  String get coNotNow => 'Not now';

  @override
  String get coOffline =>
      'The coach works through the NoSmoke server. Connect it in Settings.';

  @override
  String get coError => 'Couldn\'t answer. Try again or open SOS.';

  @override
  String get coSos => 'Open SOS';

  @override
  String get coCrisis =>
      'I\'m so sorry it\'s this hard right now. This matters more than cigarettes. Please talk to someone close to you right now or call your country\'s emergency number. Help is available.';

  @override
  String get setLanguage => 'Language';

  @override
  String get setLanguageSystem => 'Same as device';
}
