import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_kk.dart';
import 'app_localizations_ru.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppL10n
/// returned by `AppL10n.of(context)`.
///
/// Applications need to include `AppL10n.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppL10n.localizationsDelegates,
///   supportedLocales: AppL10n.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppL10n.supportedLocales
/// property.
abstract class AppL10n {
  AppL10n(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppL10n of(BuildContext context) {
    return Localizations.of<AppL10n>(context, AppL10n)!;
  }

  static const LocalizationsDelegate<AppL10n> delegate = _AppL10nDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('kk'),
    Locale('ru'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'NoSmoke'**
  String get appTitle;

  /// No description provided for @tabHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get tabHome;

  /// No description provided for @tabDiary.
  ///
  /// In en, this message translates to:
  /// **'Diary'**
  String get tabDiary;

  /// No description provided for @tabHealth.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get tabHealth;

  /// No description provided for @tabCommunity.
  ///
  /// In en, this message translates to:
  /// **'Community'**
  String get tabCommunity;

  /// No description provided for @tabChallenges.
  ///
  /// In en, this message translates to:
  /// **'Rewards'**
  String get tabChallenges;

  /// No description provided for @tabSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get tabSettings;

  /// No description provided for @startupFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load\nyour data'**
  String get startupFailedTitle;

  /// No description provided for @startupFailedBody.
  ///
  /// In en, this message translates to:
  /// **'Your progress is not lost.'**
  String get startupFailedBody;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// No description provided for @onbWelcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'You\'ve already taken the first step'**
  String get onbWelcomeTitle;

  /// No description provided for @onbWelcomeBody.
  ///
  /// In en, this message translates to:
  /// **'Answer a few questions and we\'ll build a plan just for you. It takes a couple of minutes.'**
  String get onbWelcomeBody;

  /// No description provided for @onbStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get onbStart;

  /// No description provided for @onbReady.
  ///
  /// In en, this message translates to:
  /// **'Let\'s go'**
  String get onbReady;

  /// No description provided for @onbSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get onbSkip;

  /// No description provided for @onbNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get onbNext;

  /// No description provided for @onbCigsTitle.
  ///
  /// In en, this message translates to:
  /// **'How many cigarettes do you smoke a day?'**
  String get onbCigsTitle;

  /// No description provided for @onbPerDay.
  ///
  /// In en, this message translates to:
  /// **'per day'**
  String get onbPerDay;

  /// No description provided for @onbPriceTitle.
  ///
  /// In en, this message translates to:
  /// **'How much does a pack cost?'**
  String get onbPriceTitle;

  /// No description provided for @onbPriceSubtitle.
  ///
  /// In en, this message translates to:
  /// **'This is how we calculate how much money you\'ll save.'**
  String get onbPriceSubtitle;

  /// No description provided for @onbPackPrice.
  ///
  /// In en, this message translates to:
  /// **'Pack price'**
  String get onbPackPrice;

  /// No description provided for @onbCigsPerPack.
  ///
  /// In en, this message translates to:
  /// **'cigarettes per pack'**
  String get onbCigsPerPack;

  /// No description provided for @onbYearsTitle.
  ///
  /// In en, this message translates to:
  /// **'How many years have you smoked?'**
  String get onbYearsTitle;

  /// No description provided for @onbYears.
  ///
  /// In en, this message translates to:
  /// **'years'**
  String get onbYears;

  /// No description provided for @onbTriggersTitle.
  ///
  /// In en, this message translates to:
  /// **'When are cravings strongest?'**
  String get onbTriggersTitle;

  /// No description provided for @onbTriggersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'We\'ll send support before these moments. Pick everything that fits.'**
  String get onbTriggersSubtitle;

  /// No description provided for @onbMotivationTitle.
  ///
  /// In en, this message translates to:
  /// **'Why do you want to quit?'**
  String get onbMotivationTitle;

  /// No description provided for @onbMotivationSubtitle.
  ///
  /// In en, this message translates to:
  /// **'We\'ll show this when it gets hard. Your own words work best.'**
  String get onbMotivationSubtitle;

  /// No description provided for @onbOwnWords.
  ///
  /// In en, this message translates to:
  /// **'In your own words'**
  String get onbOwnWords;

  /// No description provided for @onbOptional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get onbOptional;

  /// No description provided for @onbModeTitle.
  ///
  /// In en, this message translates to:
  /// **'How will we quit?'**
  String get onbModeTitle;

  /// No description provided for @onbModeCold.
  ///
  /// In en, this message translates to:
  /// **'Cold turkey'**
  String get onbModeCold;

  /// No description provided for @onbModeColdSub.
  ///
  /// In en, this message translates to:
  /// **'No cigarettes at all from the chosen date'**
  String get onbModeColdSub;

  /// No description provided for @onbModeGradual.
  ///
  /// In en, this message translates to:
  /// **'Gradually'**
  String get onbModeGradual;

  /// No description provided for @onbModeGradualSub.
  ///
  /// In en, this message translates to:
  /// **'Fewer every week until we reach zero'**
  String get onbModeGradualSub;

  /// No description provided for @onbStartDate.
  ///
  /// In en, this message translates to:
  /// **'Start date'**
  String get onbStartDate;

  /// No description provided for @onbDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get onbDone;

  /// No description provided for @onbSummaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Your plan is ready'**
  String get onbSummaryTitle;

  /// No description provided for @onbSumStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get onbSumStart;

  /// No description provided for @onbSumMode.
  ///
  /// In en, this message translates to:
  /// **'Method'**
  String get onbSumMode;

  /// No description provided for @onbSumByWeek.
  ///
  /// In en, this message translates to:
  /// **'Daily limit by week'**
  String get onbSumByWeek;

  /// No description provided for @onbSumMonth.
  ///
  /// In en, this message translates to:
  /// **'You\'ll save in a month'**
  String get onbSumMonth;

  /// No description provided for @onbSumYear.
  ///
  /// In en, this message translates to:
  /// **'You\'ll save in a year'**
  String get onbSumYear;

  /// No description provided for @onbSumReason.
  ///
  /// In en, this message translates to:
  /// **'Your reason'**
  String get onbSumReason;

  /// No description provided for @onbAdvice.
  ///
  /// In en, this message translates to:
  /// **'Tip'**
  String get onbAdvice;

  /// No description provided for @onbDoctor.
  ///
  /// In en, this message translates to:
  /// **'With this much smoking history, it\'s worth discussing nicotine replacement therapy with a doctor. It improves your chances of success.'**
  String get onbDoctor;

  /// No description provided for @trigCoffee.
  ///
  /// In en, this message translates to:
  /// **'Coffee'**
  String get trigCoffee;

  /// No description provided for @trigStress.
  ///
  /// In en, this message translates to:
  /// **'Stress'**
  String get trigStress;

  /// No description provided for @trigAlcohol.
  ///
  /// In en, this message translates to:
  /// **'Alcohol'**
  String get trigAlcohol;

  /// No description provided for @trigAfterMeal.
  ///
  /// In en, this message translates to:
  /// **'After a meal'**
  String get trigAfterMeal;

  /// No description provided for @trigWorkBreak.
  ///
  /// In en, this message translates to:
  /// **'Work break'**
  String get trigWorkBreak;

  /// No description provided for @trigCompany.
  ///
  /// In en, this message translates to:
  /// **'Company'**
  String get trigCompany;

  /// No description provided for @trigBoredom.
  ///
  /// In en, this message translates to:
  /// **'Boredom'**
  String get trigBoredom;

  /// No description provided for @motHealth.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get motHealth;

  /// No description provided for @motFamily.
  ///
  /// In en, this message translates to:
  /// **'Family'**
  String get motFamily;

  /// No description provided for @motMoney.
  ///
  /// In en, this message translates to:
  /// **'Money'**
  String get motMoney;

  /// No description provided for @motSport.
  ///
  /// In en, this message translates to:
  /// **'Sport'**
  String get motSport;

  /// No description provided for @motPregnancy.
  ///
  /// In en, this message translates to:
  /// **'Pregnancy'**
  String get motPregnancy;

  /// No description provided for @motFreedom.
  ///
  /// In en, this message translates to:
  /// **'Freedom from addiction'**
  String get motFreedom;

  /// No description provided for @helperLink.
  ///
  /// In en, this message translates to:
  /// **'I want to help someone quit'**
  String get helperLink;

  /// No description provided for @helperTitle.
  ///
  /// In en, this message translates to:
  /// **'Help someone quit'**
  String get helperTitle;

  /// No description provided for @helperIntro.
  ///
  /// In en, this message translates to:
  /// **'Pressure and guilt rarely work. Facts, patience and your support do. Start with the numbers: they\'re the easiest thing to talk about calmly.'**
  String get helperIntro;

  /// No description provided for @helperCalcHeader.
  ///
  /// In en, this message translates to:
  /// **'What the cigarettes cost them'**
  String get helperCalcHeader;

  /// No description provided for @helperCigsPerDay.
  ///
  /// In en, this message translates to:
  /// **'Cigarettes per day'**
  String get helperCigsPerDay;

  /// No description provided for @helperPackPrice.
  ///
  /// In en, this message translates to:
  /// **'Pack price'**
  String get helperPackPrice;

  /// No description provided for @helperPerMonth.
  ///
  /// In en, this message translates to:
  /// **'Per month'**
  String get helperPerMonth;

  /// No description provided for @helperPerYear.
  ///
  /// In en, this message translates to:
  /// **'Per year'**
  String get helperPerYear;

  /// No description provided for @helperPerTenYears.
  ///
  /// In en, this message translates to:
  /// **'In 10 years'**
  String get helperPerTenYears;

  /// No description provided for @helperTalkHeader.
  ///
  /// In en, this message translates to:
  /// **'How to talk about it'**
  String get helperTalkHeader;

  /// No description provided for @helperDo1.
  ///
  /// In en, this message translates to:
  /// **'Ask why they smoke and listen without judging.'**
  String get helperDo1;

  /// No description provided for @helperDo2.
  ///
  /// In en, this message translates to:
  /// **'Say you care about them, not that smoking is bad.'**
  String get helperDo2;

  /// No description provided for @helperDo3.
  ///
  /// In en, this message translates to:
  /// **'Offer concrete help: walk together, be the person they can call.'**
  String get helperDo3;

  /// No description provided for @helperDo4.
  ///
  /// In en, this message translates to:
  /// **'Celebrate every smoke-free day, however small.'**
  String get helperDo4;

  /// No description provided for @helperDont1.
  ///
  /// In en, this message translates to:
  /// **'Don\'t nag, shame or scare. It makes people smoke more.'**
  String get helperDont1;

  /// No description provided for @helperDont2.
  ///
  /// In en, this message translates to:
  /// **'Don\'t take a slip as a failure. Most people need several tries.'**
  String get helperDont2;

  /// No description provided for @helperDont3.
  ///
  /// In en, this message translates to:
  /// **'Don\'t hide their cigarettes or give ultimatums.'**
  String get helperDont3;

  /// No description provided for @helperDoHeader.
  ///
  /// In en, this message translates to:
  /// **'What works'**
  String get helperDoHeader;

  /// No description provided for @helperDontHeader.
  ///
  /// In en, this message translates to:
  /// **'What doesn\'t'**
  String get helperDontHeader;

  /// No description provided for @helperShare.
  ///
  /// In en, this message translates to:
  /// **'Send them the numbers'**
  String get helperShare;

  /// No description provided for @helperCardTitle.
  ///
  /// In en, this message translates to:
  /// **'A card for them'**
  String get helperCardTitle;

  /// No description provided for @helperCardCosts.
  ///
  /// In en, this message translates to:
  /// **'Smoking costs'**
  String get helperCardCosts;

  /// No description provided for @helperCardPerYear.
  ///
  /// In en, this message translates to:
  /// **'a year'**
  String get helperCardPerYear;

  /// No description provided for @helperCardPerTenYears.
  ///
  /// In en, this message translates to:
  /// **'in 10 years'**
  String get helperCardPerTenYears;

  /// No description provided for @helperCardCta.
  ///
  /// In en, this message translates to:
  /// **'You can quit. It\'s easier together.'**
  String get helperCardCta;

  /// No description provided for @helperCardDownload.
  ///
  /// In en, this message translates to:
  /// **'Get NoSmoke:'**
  String get helperCardDownload;

  /// No description provided for @helperShareText.
  ///
  /// In en, this message translates to:
  /// **'I did the math: smoking costs about {perYear} a year, {perTenYears} in 10 years. I\'m not judging. I just want you healthy, and I\'ll help however I can. NoSmoke helps with quitting: {link}'**
  String helperShareText(String perYear, String perTenYears, String link);

  /// No description provided for @helperBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get helperBack;

  /// No description provided for @onbRemindersTitle.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get onbRemindersTitle;

  /// No description provided for @onbRemindersBody.
  ///
  /// In en, this message translates to:
  /// **'A morning boost, an evening check-in and a heads-up before your hardest hours. People who turn this on stay on track far more often.'**
  String get onbRemindersBody;

  /// No description provided for @cigsUnit.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, one{cigarette} other{cigarettes}}'**
  String cigsUnit(int n);

  /// No description provided for @daysUnit.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, one{day} other{days}}'**
  String daysUnit(int n);

  /// No description provided for @durDays.
  ///
  /// In en, this message translates to:
  /// **'{d} d {hms}'**
  String durDays(int d, String hms);

  /// No description provided for @agoJustNow.
  ///
  /// In en, this message translates to:
  /// **'just now'**
  String get agoJustNow;

  /// No description provided for @agoMinutes.
  ///
  /// In en, this message translates to:
  /// **'{n} min ago'**
  String agoMinutes(int n);

  /// No description provided for @agoHours.
  ///
  /// In en, this message translates to:
  /// **'{n} h ago'**
  String agoHours(int n);

  /// No description provided for @agoYesterday.
  ///
  /// In en, this message translates to:
  /// **'yesterday'**
  String get agoYesterday;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @yourReason.
  ///
  /// In en, this message translates to:
  /// **'Your reason'**
  String get yourReason;

  /// No description provided for @support.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get support;

  /// No description provided for @progToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get progToday;

  /// No description provided for @progMoreMessages.
  ///
  /// In en, this message translates to:
  /// **'And {n} more messages'**
  String progMoreMessages(int n);

  /// No description provided for @progMessageFromLoved.
  ///
  /// In en, this message translates to:
  /// **'Message from someone close'**
  String get progMessageFromLoved;

  /// No description provided for @progWeeklyTitle.
  ///
  /// In en, this message translates to:
  /// **'Weekly summary'**
  String get progWeeklyTitle;

  /// No description provided for @progWeeklySub.
  ///
  /// In en, this message translates to:
  /// **'Wins, triggers, savings'**
  String get progWeeklySub;

  /// No description provided for @progMaintenance.
  ///
  /// In en, this message translates to:
  /// **'Maintenance mode · {title}'**
  String progMaintenance(String title);

  /// No description provided for @progSmokedOne.
  ///
  /// In en, this message translates to:
  /// **'Log a cigarette'**
  String get progSmokedOne;

  /// No description provided for @goalHeader.
  ///
  /// In en, this message translates to:
  /// **'Goal'**
  String get goalHeader;

  /// No description provided for @goalSet.
  ///
  /// In en, this message translates to:
  /// **'Set a goal'**
  String get goalSet;

  /// No description provided for @goalSetSub.
  ///
  /// In en, this message translates to:
  /// **'What are you saving for? The money will feel closer'**
  String get goalSetSub;

  /// No description provided for @goalReached.
  ///
  /// In en, this message translates to:
  /// **'Goal reached! {amount} saved.'**
  String goalReached(String amount);

  /// No description provided for @goalProgress.
  ///
  /// In en, this message translates to:
  /// **'{saved} of {target}'**
  String goalProgress(String saved, String target);

  /// No description provided for @goalDaysLeft.
  ///
  /// In en, this message translates to:
  /// **' · about {n} {unit} left'**
  String goalDaysLeft(int n, String unit);

  /// No description provided for @sosButton.
  ///
  /// In en, this message translates to:
  /// **'I want to smoke — help'**
  String get sosButton;

  /// No description provided for @progBeforeStart.
  ///
  /// In en, this message translates to:
  /// **'Until start'**
  String get progBeforeStart;

  /// No description provided for @progStartOn.
  ///
  /// In en, this message translates to:
  /// **'Start: {date}'**
  String progStartOn(String date);

  /// No description provided for @progSmokeFree.
  ///
  /// In en, this message translates to:
  /// **'Smoke-free'**
  String get progSmokeFree;

  /// No description provided for @progDay.
  ///
  /// In en, this message translates to:
  /// **'Program day: {n}'**
  String progDay(int n);

  /// No description provided for @progRelapses.
  ///
  /// In en, this message translates to:
  /// **' · slips: {n}'**
  String progRelapses(int n);

  /// No description provided for @progLimitToday.
  ///
  /// In en, this message translates to:
  /// **'Today\'s limit'**
  String get progLimitToday;

  /// No description provided for @progDayQuitOn.
  ///
  /// In en, this message translates to:
  /// **'Program day: {n}. You quit completely on {date}.'**
  String progDayQuitOn(int n, String date);

  /// No description provided for @dayClean.
  ///
  /// In en, this message translates to:
  /// **'no slips'**
  String get dayClean;

  /// No description provided for @dayRelapse.
  ///
  /// In en, this message translates to:
  /// **'slip'**
  String get dayRelapse;

  /// No description provided for @dayNotStarted.
  ///
  /// In en, this message translates to:
  /// **'before start'**
  String get dayNotStarted;

  /// No description provided for @durDH.
  ///
  /// In en, this message translates to:
  /// **'{d}d {h}h'**
  String durDH(int d, int h);

  /// No description provided for @durHM.
  ///
  /// In en, this message translates to:
  /// **'{h}h {m}m'**
  String durHM(int h, int m);

  /// No description provided for @statSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get statSaved;

  /// No description provided for @statAvoided.
  ///
  /// In en, this message translates to:
  /// **'Not smoked'**
  String get statAvoided;

  /// No description provided for @statLife.
  ///
  /// In en, this message translates to:
  /// **'Life regained'**
  String get statLife;

  /// No description provided for @progAllMilestones.
  ///
  /// In en, this message translates to:
  /// **'All health milestones passed'**
  String get progAllMilestones;

  /// No description provided for @progNextMilestone.
  ///
  /// In en, this message translates to:
  /// **'Next milestone · {title}'**
  String progNextMilestone(String title);

  /// No description provided for @sosTip1.
  ///
  /// In en, this message translates to:
  /// **'Drink a glass of cold water in small sips'**
  String get sosTip1;

  /// No description provided for @sosTip2.
  ///
  /// In en, this message translates to:
  /// **'Take a walk or do 10 squats'**
  String get sosTip2;

  /// No description provided for @sosTip3.
  ///
  /// In en, this message translates to:
  /// **'Chew gum or a carrot'**
  String get sosTip3;

  /// No description provided for @sosTip4.
  ///
  /// In en, this message translates to:
  /// **'Wash your face with cold water'**
  String get sosTip4;

  /// No description provided for @sosTip5.
  ///
  /// In en, this message translates to:
  /// **'Text a friend or someone close'**
  String get sosTip5;

  /// No description provided for @sosFallbackWhy.
  ///
  /// In en, this message translates to:
  /// **'You\'ve come a long way. Don\'t give up now.'**
  String get sosFallbackWhy;

  /// No description provided for @sosPhoneFail.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the phone'**
  String get sosPhoneFail;

  /// No description provided for @sosOvercameSnack.
  ///
  /// In en, this message translates to:
  /// **'Well done! Another craving behind you.'**
  String get sosOvercameSnack;

  /// No description provided for @sosTitle.
  ///
  /// In en, this message translates to:
  /// **'The craving will pass'**
  String get sosTitle;

  /// No description provided for @sosTimeDone.
  ///
  /// In en, this message translates to:
  /// **'Five minutes passed'**
  String get sosTimeDone;

  /// No description provided for @sosTimeLeft.
  ///
  /// In en, this message translates to:
  /// **'Remaining'**
  String get sosTimeLeft;

  /// No description provided for @sosWeakened.
  ///
  /// In en, this message translates to:
  /// **'The craving should fade. You did it.'**
  String get sosWeakened;

  /// No description provided for @sosLasts.
  ///
  /// In en, this message translates to:
  /// **'A craving usually lasts 3–5 minutes. Just ride it out.'**
  String get sosLasts;

  /// No description provided for @sosInhale.
  ///
  /// In en, this message translates to:
  /// **'Inhale…'**
  String get sosInhale;

  /// No description provided for @sosExhale.
  ///
  /// In en, this message translates to:
  /// **'Exhale…'**
  String get sosExhale;

  /// No description provided for @sosDistract.
  ///
  /// In en, this message translates to:
  /// **'What to do instead'**
  String get sosDistract;

  /// No description provided for @sosWhatTriggered.
  ///
  /// In en, this message translates to:
  /// **'What triggered it?'**
  String get sosWhatTriggered;

  /// No description provided for @sosWhatHelped.
  ///
  /// In en, this message translates to:
  /// **'What helped?'**
  String get sosWhatHelped;

  /// No description provided for @sosCallFriend.
  ///
  /// In en, this message translates to:
  /// **'Call a friend'**
  String get sosCallFriend;

  /// No description provided for @sosCallName.
  ///
  /// In en, this message translates to:
  /// **'Call: {name}'**
  String sosCallName(String name);

  /// No description provided for @sosOvercame.
  ///
  /// In en, this message translates to:
  /// **'The craving passed'**
  String get sosOvercame;

  /// No description provided for @sosSmokedAnyway.
  ///
  /// In en, this message translates to:
  /// **'I smoked anyway'**
  String get sosSmokedAnyway;

  /// No description provided for @coWater.
  ///
  /// In en, this message translates to:
  /// **'Water'**
  String get coWater;

  /// No description provided for @coWalk.
  ///
  /// In en, this message translates to:
  /// **'Walk'**
  String get coWalk;

  /// No description provided for @coBreath.
  ///
  /// In en, this message translates to:
  /// **'Breathing'**
  String get coBreath;

  /// No description provided for @coGum.
  ///
  /// In en, this message translates to:
  /// **'Gum'**
  String get coGum;

  /// No description provided for @coCall.
  ///
  /// In en, this message translates to:
  /// **'Called a friend'**
  String get coCall;

  /// No description provided for @coSquats.
  ///
  /// In en, this message translates to:
  /// **'Squats'**
  String get coSquats;

  /// No description provided for @coWash.
  ///
  /// In en, this message translates to:
  /// **'Washing face'**
  String get coWash;

  /// No description provided for @setTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get setTitle;

  /// No description provided for @setByPlan.
  ///
  /// In en, this message translates to:
  /// **'By plan'**
  String get setByPlan;

  /// No description provided for @setReminders.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get setReminders;

  /// No description provided for @setRemindersSub.
  ///
  /// In en, this message translates to:
  /// **'Morning motivation, evening check-in and a warning before risky times'**
  String get setRemindersSub;

  /// No description provided for @setNoPermission.
  ///
  /// In en, this message translates to:
  /// **'No notification permission. Allow it in system settings.'**
  String get setNoPermission;

  /// No description provided for @setPlan.
  ///
  /// In en, this message translates to:
  /// **'Plan'**
  String get setPlan;

  /// No description provided for @setStartDate.
  ///
  /// In en, this message translates to:
  /// **'Start date'**
  String get setStartDate;

  /// No description provided for @setMode.
  ///
  /// In en, this message translates to:
  /// **'Method'**
  String get setMode;

  /// No description provided for @setLimit.
  ///
  /// In en, this message translates to:
  /// **'Daily limit'**
  String get setLimit;

  /// No description provided for @setLimitPlan.
  ///
  /// In en, this message translates to:
  /// **'Currently by plan'**
  String get setLimitPlan;

  /// No description provided for @setLimitCustom.
  ///
  /// In en, this message translates to:
  /// **'Set by you'**
  String get setLimitCustom;

  /// No description provided for @setCurrency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get setCurrency;

  /// No description provided for @setCurrencyNone.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get setCurrencyNone;

  /// No description provided for @setCommunity.
  ///
  /// In en, this message translates to:
  /// **'Community and AI'**
  String get setCommunity;

  /// No description provided for @setServerFooter.
  ///
  /// In en, this message translates to:
  /// **'The server is needed for the feed and close ones. Connection is anonymous: the app gets a random nickname.'**
  String get setServerFooter;

  /// No description provided for @setServer.
  ///
  /// In en, this message translates to:
  /// **'Server'**
  String get setServer;

  /// No description provided for @setConnectedAs.
  ///
  /// In en, this message translates to:
  /// **'Connected as {nick}'**
  String setConnectedAs(String nick);

  /// No description provided for @setNotConnected.
  ///
  /// In en, this message translates to:
  /// **'Not connected'**
  String get setNotConnected;

  /// No description provided for @setDisconnect.
  ///
  /// In en, this message translates to:
  /// **'Disconnect and delete my data'**
  String get setDisconnect;

  /// No description provided for @setDisconnectSub.
  ///
  /// In en, this message translates to:
  /// **'Posts, links and summary will be deleted from the server'**
  String get setDisconnectSub;

  /// No description provided for @setDisconnectQ.
  ///
  /// In en, this message translates to:
  /// **'Disconnect the server?'**
  String get setDisconnectQ;

  /// No description provided for @setDisconnectMsg.
  ///
  /// In en, this message translates to:
  /// **'Your data on the server will be deleted.'**
  String get setDisconnectMsg;

  /// No description provided for @setSubscription.
  ///
  /// In en, this message translates to:
  /// **'Subscription'**
  String get setSubscription;

  /// No description provided for @setSubActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get setSubActive;

  /// No description provided for @setSubFeatures.
  ///
  /// In en, this message translates to:
  /// **'Weekly summary, widgets'**
  String get setSubFeatures;

  /// No description provided for @setData.
  ///
  /// In en, this message translates to:
  /// **'Data'**
  String get setData;

  /// No description provided for @setReset.
  ///
  /// In en, this message translates to:
  /// **'Start over'**
  String get setReset;

  /// No description provided for @setResetSub.
  ///
  /// In en, this message translates to:
  /// **'Deletes your profile, diary and slips'**
  String get setResetSub;

  /// No description provided for @setResetQ.
  ///
  /// In en, this message translates to:
  /// **'Start over?'**
  String get setResetQ;

  /// No description provided for @setResetMsg.
  ///
  /// In en, this message translates to:
  /// **'All data will be deleted.'**
  String get setResetMsg;

  /// No description provided for @setFriend.
  ///
  /// In en, this message translates to:
  /// **'Friend to call in SOS'**
  String get setFriend;

  /// No description provided for @setFriendNone.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get setFriendNone;

  /// No description provided for @setRemoveContact.
  ///
  /// In en, this message translates to:
  /// **'Remove contact'**
  String get setRemoveContact;

  /// No description provided for @curTitle.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get curTitle;

  /// No description provided for @friendTitle.
  ///
  /// In en, this message translates to:
  /// **'Who to call in a hard moment?'**
  String get friendTitle;

  /// No description provided for @friendName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get friendName;

  /// No description provided for @friendPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get friendPhone;

  /// No description provided for @friendBadPhone.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid number'**
  String get friendBadPhone;

  /// No description provided for @friendFromContacts.
  ///
  /// In en, this message translates to:
  /// **'Choose from contacts'**
  String get friendFromContacts;

  /// No description provided for @relMsg.
  ///
  /// In en, this message translates to:
  /// **'It\'s part of the journey. You\'re {days} days into the program and saved {money}. Keep going!'**
  String relMsg(int days, String money);

  /// No description provided for @relTitle.
  ///
  /// In en, this message translates to:
  /// **'It happens. It\'s not the end'**
  String get relTitle;

  /// No description provided for @relBody.
  ///
  /// In en, this message translates to:
  /// **'A slip doesn\'t reset your progress. Your days, money and achievements stay with you. What matters is understanding what went wrong and moving on.'**
  String get relBody;

  /// No description provided for @relHowMany.
  ///
  /// In en, this message translates to:
  /// **'How many cigarettes did you smoke?'**
  String get relHowMany;

  /// No description provided for @relTrigger.
  ///
  /// In en, this message translates to:
  /// **'What triggered it?'**
  String get relTrigger;

  /// No description provided for @relSave.
  ///
  /// In en, this message translates to:
  /// **'Log it and continue'**
  String get relSave;

  /// No description provided for @goalNew.
  ///
  /// In en, this message translates to:
  /// **'New goal'**
  String get goalNew;

  /// No description provided for @goalSheetSub.
  ///
  /// In en, this message translates to:
  /// **'What do you want to spend the saved money on?'**
  String get goalSheetSub;

  /// No description provided for @goalName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get goalName;

  /// No description provided for @goalNameHint.
  ///
  /// In en, this message translates to:
  /// **'For example, sneakers'**
  String get goalNameHint;

  /// No description provided for @goalAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get goalAmount;

  /// No description provided for @goalAmountCur.
  ///
  /// In en, this message translates to:
  /// **'Amount, {cur}'**
  String goalAmountCur(String cur);

  /// No description provided for @goalDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete goal'**
  String get goalDelete;

  /// No description provided for @diaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Diary'**
  String get diaryTitle;

  /// No description provided for @diaryAdd.
  ///
  /// In en, this message translates to:
  /// **'Add entry'**
  String get diaryAdd;

  /// No description provided for @diaryEntries.
  ///
  /// In en, this message translates to:
  /// **'Entries · {n}'**
  String diaryEntries(int n);

  /// No description provided for @diaryNoTrigger.
  ///
  /// In en, this message translates to:
  /// **'No trigger'**
  String get diaryNoTrigger;

  /// No description provided for @diaryStrength.
  ///
  /// In en, this message translates to:
  /// **' · strength {n}/5'**
  String diaryStrength(int n);

  /// No description provided for @diaryHelped.
  ///
  /// In en, this message translates to:
  /// **' · helped: {what}'**
  String diaryHelped(String what);

  /// No description provided for @diaryEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet'**
  String get diaryEmptyTitle;

  /// No description provided for @diaryEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'No entries yet. Note the moments when you crave a cigarette and the app will find your triggers.'**
  String get diaryEmptyBody;

  /// No description provided for @diaryNeedMore.
  ///
  /// In en, this message translates to:
  /// **'Add a couple more entries and your patterns will appear here.'**
  String get diaryNeedMore;

  /// No description provided for @diaryMostOften.
  ///
  /// In en, this message translates to:
  /// **'Cravings are strongest with: {trigger}.'**
  String diaryMostOften(String trigger);

  /// No description provided for @diaryPeak.
  ///
  /// In en, this message translates to:
  /// **'Craving peak is around {hour}:00. We\'ll send a reminder then.'**
  String diaryPeak(String hour);

  /// No description provided for @diaryPatterns.
  ///
  /// In en, this message translates to:
  /// **'Your patterns'**
  String get diaryPatterns;

  /// No description provided for @diaryNewEntry.
  ///
  /// In en, this message translates to:
  /// **'New entry'**
  String get diaryNewEntry;

  /// No description provided for @diaryIntensity.
  ///
  /// In en, this message translates to:
  /// **'Craving strength'**
  String get diaryIntensity;

  /// No description provided for @diaryNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get diaryNote;

  /// No description provided for @riskTitle.
  ///
  /// In en, this message translates to:
  /// **'Risky time ahead'**
  String get riskTitle;

  /// No description provided for @riskUsually.
  ///
  /// In en, this message translates to:
  /// **'You usually crave a cigarette around this time.'**
  String get riskUsually;

  /// No description provided for @riskUsuallyTrigger.
  ///
  /// In en, this message translates to:
  /// **'You usually crave a cigarette around this time ({trigger}).'**
  String riskUsuallyTrigger(String trigger);

  /// No description provided for @riskHelped.
  ///
  /// In en, this message translates to:
  /// **'Last time this helped: {what}.'**
  String riskHelped(String what);

  /// No description provided for @riskPlan.
  ///
  /// In en, this message translates to:
  /// **'Get a plan ready.'**
  String get riskPlan;

  /// No description provided for @healthTitle.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get healthTitle;

  /// No description provided for @healthTabTimeline.
  ///
  /// In en, this message translates to:
  /// **'Timeline'**
  String get healthTabTimeline;

  /// No description provided for @healthTabAchievements.
  ///
  /// In en, this message translates to:
  /// **'Achievements'**
  String get healthTabAchievements;

  /// No description provided for @healthTabMetrics.
  ///
  /// In en, this message translates to:
  /// **'Metrics'**
  String get healthTabMetrics;

  /// No description provided for @healthTimelineLater.
  ///
  /// In en, this message translates to:
  /// **'The timeline starts when you fully quit.'**
  String get healthTimelineLater;

  /// No description provided for @healthUnlocked.
  ///
  /// In en, this message translates to:
  /// **'Unlocked {n} of {total}'**
  String healthUnlocked(int n, int total);

  /// No description provided for @hm1t.
  ///
  /// In en, this message translates to:
  /// **'20 minutes'**
  String get hm1t;

  /// No description provided for @hm1d.
  ///
  /// In en, this message translates to:
  /// **'Heart rate and blood pressure return to normal.'**
  String get hm1d;

  /// No description provided for @hm2t.
  ///
  /// In en, this message translates to:
  /// **'8 hours'**
  String get hm2t;

  /// No description provided for @hm2d.
  ///
  /// In en, this message translates to:
  /// **'Carbon monoxide in your blood drops and oxygen levels rise.'**
  String get hm2d;

  /// No description provided for @hm3t.
  ///
  /// In en, this message translates to:
  /// **'24 hours'**
  String get hm3t;

  /// No description provided for @hm3d.
  ///
  /// In en, this message translates to:
  /// **'The risk of a heart attack starts to fall.'**
  String get hm3d;

  /// No description provided for @hm4t.
  ///
  /// In en, this message translates to:
  /// **'48 hours'**
  String get hm4t;

  /// No description provided for @hm4d.
  ///
  /// In en, this message translates to:
  /// **'Smell and taste noticeably improve, nicotine leaves your body.'**
  String get hm4d;

  /// No description provided for @hm5t.
  ///
  /// In en, this message translates to:
  /// **'72 hours'**
  String get hm5t;

  /// No description provided for @hm5d.
  ///
  /// In en, this message translates to:
  /// **'Breathing gets easier as your bronchi relax.'**
  String get hm5d;

  /// No description provided for @hm6t.
  ///
  /// In en, this message translates to:
  /// **'2 weeks'**
  String get hm6t;

  /// No description provided for @hm6d.
  ///
  /// In en, this message translates to:
  /// **'Circulation improves, walking and exercise get easier.'**
  String get hm6d;

  /// No description provided for @hm7t.
  ///
  /// In en, this message translates to:
  /// **'1 month'**
  String get hm7t;

  /// No description provided for @hm7d.
  ///
  /// In en, this message translates to:
  /// **'Coughing and shortness of breath ease, your lungs begin to clear.'**
  String get hm7d;

  /// No description provided for @hm8t.
  ///
  /// In en, this message translates to:
  /// **'3 months'**
  String get hm8t;

  /// No description provided for @hm8d.
  ///
  /// In en, this message translates to:
  /// **'Lung function noticeably improves.'**
  String get hm8d;

  /// No description provided for @hm9t.
  ///
  /// In en, this message translates to:
  /// **'1 year'**
  String get hm9t;

  /// No description provided for @hm9d.
  ///
  /// In en, this message translates to:
  /// **'The risk of coronary heart disease is half that of a smoker.'**
  String get hm9d;

  /// No description provided for @hdPlusTitle.
  ///
  /// In en, this message translates to:
  /// **'Health metrics in NoSmoke+'**
  String get hdPlusTitle;

  /// No description provided for @hdPlusBody.
  ///
  /// In en, this message translates to:
  /// **'See how your resting heart rate and activity changed after quitting.'**
  String get hdPlusBody;

  /// No description provided for @learnMore.
  ///
  /// In en, this message translates to:
  /// **'Learn more'**
  String get learnMore;

  /// No description provided for @hdRealTitle.
  ///
  /// In en, this message translates to:
  /// **'We\'ll show real progress'**
  String get hdRealTitle;

  /// No description provided for @hdRealBody.
  ///
  /// In en, this message translates to:
  /// **'Connect Apple Health or Health Connect: we only read resting heart rate and steps and compare the period before quitting with the last two weeks. Data stays on your device.'**
  String get hdRealBody;

  /// No description provided for @hdDenied.
  ///
  /// In en, this message translates to:
  /// **'Access not granted. Allow reading in your health settings.'**
  String get hdDenied;

  /// No description provided for @hdUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Health data isn\'t available on this device.'**
  String get hdUnavailable;

  /// No description provided for @hdConnect.
  ///
  /// In en, this message translates to:
  /// **'Connect health data'**
  String get hdConnect;

  /// No description provided for @hdTooLittle.
  ///
  /// In en, this message translates to:
  /// **'Not enough data yet. We need at least 3 days of heart rate or steps after quitting.'**
  String get hdTooLittle;

  /// No description provided for @hdLast2Weeks.
  ///
  /// In en, this message translates to:
  /// **'Last 2 weeks'**
  String get hdLast2Weeks;

  /// No description provided for @hdFooter.
  ///
  /// In en, this message translates to:
  /// **'Compared with the two weeks before quitting. This is not a medical assessment.'**
  String get hdFooter;

  /// No description provided for @hdRestingHr.
  ///
  /// In en, this message translates to:
  /// **'Resting heart rate'**
  String get hdRestingHr;

  /// No description provided for @hdBpm.
  ///
  /// In en, this message translates to:
  /// **'bpm'**
  String get hdBpm;

  /// No description provided for @hdSteps.
  ///
  /// In en, this message translates to:
  /// **'Steps per day'**
  String get hdSteps;

  /// No description provided for @hdDelta.
  ///
  /// In en, this message translates to:
  /// **'{sign}{value}{unit} vs. before quitting'**
  String hdDelta(String sign, int value, String unit);

  /// No description provided for @achSeed.
  ///
  /// In en, this message translates to:
  /// **'Seed'**
  String get achSeed;

  /// No description provided for @achSprout.
  ///
  /// In en, this message translates to:
  /// **'Sprout'**
  String get achSprout;

  /// No description provided for @achShoot.
  ///
  /// In en, this message translates to:
  /// **'Shoot'**
  String get achShoot;

  /// No description provided for @achBud.
  ///
  /// In en, this message translates to:
  /// **'Bud'**
  String get achBud;

  /// No description provided for @achBloom.
  ///
  /// In en, this message translates to:
  /// **'Bloom'**
  String get achBloom;

  /// No description provided for @achTree.
  ///
  /// In en, this message translates to:
  /// **'Strong tree'**
  String get achTree;

  /// No description provided for @achCrown.
  ///
  /// In en, this message translates to:
  /// **'Golden crown'**
  String get achCrown;

  /// No description provided for @achBreath.
  ///
  /// In en, this message translates to:
  /// **'First breath'**
  String get achBreath;

  /// No description provided for @achAir.
  ///
  /// In en, this message translates to:
  /// **'Clean air'**
  String get achAir;

  /// No description provided for @achLungs.
  ///
  /// In en, this message translates to:
  /// **'Full lungs'**
  String get achLungs;

  /// No description provided for @achDaysTitle.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, one{{n} day} other{{n} days}}'**
  String achDaysTitle(int n);

  /// No description provided for @achDaysDesc.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, one{{n} day} other{{n} days}} smoke-free'**
  String achDaysDesc(int n);

  /// No description provided for @achCigsTitle.
  ///
  /// In en, this message translates to:
  /// **'{n} cigarettes'**
  String achCigsTitle(int n);

  /// No description provided for @achCigsDesc.
  ///
  /// In en, this message translates to:
  /// **'{n} cigarettes not smoked'**
  String achCigsDesc(int n);

  /// No description provided for @achPillDays.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, one{{n} DAY} other{{n} DAYS}}'**
  String achPillDays(int n);

  /// No description provided for @achPillCigs.
  ///
  /// In en, this message translates to:
  /// **'{n} PCS'**
  String achPillCigs(int n);

  /// No description provided for @achProgDays.
  ///
  /// In en, this message translates to:
  /// **'Best streak: {cur} of {val} days'**
  String achProgDays(int cur, int val);

  /// No description provided for @achProgCigs.
  ///
  /// In en, this message translates to:
  /// **'{cur} of {val} cigarettes'**
  String achProgCigs(int cur, int val);

  /// No description provided for @achNew.
  ///
  /// In en, this message translates to:
  /// **'NEW ACHIEVEMENT'**
  String get achNew;

  /// No description provided for @achGreat.
  ///
  /// In en, this message translates to:
  /// **'Great!'**
  String get achGreat;

  /// No description provided for @wd1.
  ///
  /// In en, this message translates to:
  /// **'Monday'**
  String get wd1;

  /// No description provided for @wd2.
  ///
  /// In en, this message translates to:
  /// **'Tuesday'**
  String get wd2;

  /// No description provided for @wd3.
  ///
  /// In en, this message translates to:
  /// **'Wednesday'**
  String get wd3;

  /// No description provided for @wd4.
  ///
  /// In en, this message translates to:
  /// **'Thursday'**
  String get wd4;

  /// No description provided for @wd5.
  ///
  /// In en, this message translates to:
  /// **'Friday'**
  String get wd5;

  /// No description provided for @wd6.
  ///
  /// In en, this message translates to:
  /// **'Saturday'**
  String get wd6;

  /// No description provided for @wd7.
  ///
  /// In en, this message translates to:
  /// **'Sunday'**
  String get wd7;

  /// No description provided for @weekLetters.
  ///
  /// In en, this message translates to:
  /// **'Mo,Tu,We,Th,Fr,Sa,Su'**
  String get weekLetters;

  /// No description provided for @wrAdviceRelapse.
  ///
  /// In en, this message translates to:
  /// **'A slip this week is not a failure. Write down what triggered it and prepare a replacement for that moment.'**
  String get wrAdviceRelapse;

  /// No description provided for @wrAdviceNoHelper.
  ///
  /// In en, this message translates to:
  /// **'Think of something to replace that moment.'**
  String get wrAdviceNoHelper;

  /// No description provided for @wrAdviceHelper.
  ///
  /// In en, this message translates to:
  /// **'What helped in such moments: {what}.'**
  String wrAdviceHelper(String what);

  /// No description provided for @wrAdviceTrigger.
  ///
  /// In en, this message translates to:
  /// **'Your main trigger this week is {trigger}. {helper}'**
  String wrAdviceTrigger(String trigger, String helper);

  /// No description provided for @wrAdviceCalm.
  ///
  /// In en, this message translates to:
  /// **'A calm week. Keep it up. If the craving returns, note it in the diary.'**
  String get wrAdviceCalm;

  /// No description provided for @wrAdviceTrack.
  ///
  /// In en, this message translates to:
  /// **'Note what triggers your cravings: in a couple of weeks the app will show your patterns.'**
  String get wrAdviceTrack;

  /// No description provided for @wrShareTitle.
  ///
  /// In en, this message translates to:
  /// **'My smoke-free week:'**
  String get wrShareTitle;

  /// No description provided for @wrShareClean.
  ///
  /// In en, this message translates to:
  /// **'Days without slips: {n} of {total}'**
  String wrShareClean(int n, int total);

  /// No description provided for @wrShareAvoided.
  ///
  /// In en, this message translates to:
  /// **'Not smoked: {n}'**
  String wrShareAvoided(int n);

  /// No description provided for @wrShareSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved: {amount}'**
  String wrShareSaved(String amount);

  /// No description provided for @wrShareCravings.
  ///
  /// In en, this message translates to:
  /// **'Cravings overcome: {n} of {total}'**
  String wrShareCravings(int n, int total);

  /// No description provided for @wrTitle.
  ///
  /// In en, this message translates to:
  /// **'Weekly summary'**
  String get wrTitle;

  /// No description provided for @wrOf.
  ///
  /// In en, this message translates to:
  /// **' of {n}'**
  String wrOf(int n);

  /// No description provided for @wrCleanDays.
  ///
  /// In en, this message translates to:
  /// **'Days without slips'**
  String get wrCleanDays;

  /// No description provided for @wrAvoided.
  ///
  /// In en, this message translates to:
  /// **'Not smoked'**
  String get wrAvoided;

  /// No description provided for @wrSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get wrSaved;

  /// No description provided for @wrCravings.
  ///
  /// In en, this message translates to:
  /// **'Cravings overcome'**
  String get wrCravings;

  /// No description provided for @wrOfPair.
  ///
  /// In en, this message translates to:
  /// **'{n} of {total}'**
  String wrOfPair(int n, int total);

  /// No description provided for @wrRelapses.
  ///
  /// In en, this message translates to:
  /// **'Slips'**
  String get wrRelapses;

  /// No description provided for @wrHardestDay.
  ///
  /// In en, this message translates to:
  /// **'Hardest day'**
  String get wrHardestDay;

  /// No description provided for @wrTopTrigger.
  ///
  /// In en, this message translates to:
  /// **'Main trigger'**
  String get wrTopTrigger;

  /// No description provided for @wrTopHelper.
  ///
  /// In en, this message translates to:
  /// **'What helped most'**
  String get wrTopHelper;

  /// No description provided for @wrNextWeek.
  ///
  /// In en, this message translates to:
  /// **'For next week'**
  String get wrNextWeek;

  /// No description provided for @wrShareBtn.
  ///
  /// In en, this message translates to:
  /// **'Share summary'**
  String get wrShareBtn;

  /// No description provided for @chUnitDays.
  ///
  /// In en, this message translates to:
  /// **'days'**
  String get chUnitDays;

  /// No description provided for @chUnitTimes.
  ///
  /// In en, this message translates to:
  /// **'times'**
  String get chUnitTimes;

  /// No description provided for @ch1t.
  ///
  /// In en, this message translates to:
  /// **'A week without slips'**
  String get ch1t;

  /// No description provided for @ch1d.
  ///
  /// In en, this message translates to:
  /// **'7 days in a row without slips'**
  String get ch1d;

  /// No description provided for @ch2t.
  ///
  /// In en, this message translates to:
  /// **'Two weeks without slips'**
  String get ch2t;

  /// No description provided for @ch2d.
  ///
  /// In en, this message translates to:
  /// **'14 days in a row without slips'**
  String get ch2d;

  /// No description provided for @ch3t.
  ///
  /// In en, this message translates to:
  /// **'A month without slips'**
  String get ch3t;

  /// No description provided for @ch3d.
  ///
  /// In en, this message translates to:
  /// **'30 days in a row without slips'**
  String get ch3d;

  /// No description provided for @ch4t.
  ///
  /// In en, this message translates to:
  /// **'10 cravings beaten'**
  String get ch4t;

  /// No description provided for @ch4d.
  ///
  /// In en, this message translates to:
  /// **'Log 10 times in the diary that you made it'**
  String get ch4d;

  /// No description provided for @ch5t.
  ///
  /// In en, this message translates to:
  /// **'30 cravings beaten'**
  String get ch5t;

  /// No description provided for @ch5d.
  ///
  /// In en, this message translates to:
  /// **'Log 30 times in the diary that you made it'**
  String get ch5d;

  /// No description provided for @chHeader.
  ///
  /// In en, this message translates to:
  /// **'Challenges'**
  String get chHeader;

  /// No description provided for @chDone.
  ///
  /// In en, this message translates to:
  /// **'Completed!'**
  String get chDone;

  /// No description provided for @chProgress.
  ///
  /// In en, this message translates to:
  /// **'{n} of {goal} {unit}'**
  String chProgress(int n, int goal, String unit);

  /// No description provided for @chAccept.
  ///
  /// In en, this message translates to:
  /// **'Accept challenge'**
  String get chAccept;

  /// No description provided for @chRestart.
  ///
  /// In en, this message translates to:
  /// **'Start over'**
  String get chRestart;

  /// No description provided for @chLeave.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get chLeave;

  /// No description provided for @remMorningTitle.
  ///
  /// In en, this message translates to:
  /// **'Good morning!'**
  String get remMorningTitle;

  /// No description provided for @remMorningBody.
  ///
  /// In en, this message translates to:
  /// **'Another smoke-free day. You\'ve got this.'**
  String get remMorningBody;

  /// No description provided for @remMorningWhy.
  ///
  /// In en, this message translates to:
  /// **'Your reason: {why}. You\'ll make it today.'**
  String remMorningWhy(String why);

  /// No description provided for @remEveningTitle.
  ///
  /// In en, this message translates to:
  /// **'How was your day?'**
  String get remEveningTitle;

  /// No description provided for @remEveningBody.
  ///
  /// In en, this message translates to:
  /// **'Note whether you had a craving. It takes half a minute.'**
  String get remEveningBody;

  /// No description provided for @remWeeklyTitle.
  ///
  /// In en, this message translates to:
  /// **'Your weekly summary is ready'**
  String get remWeeklyTitle;

  /// No description provided for @remWeeklyBody.
  ///
  /// In en, this message translates to:
  /// **'See how your week went: wins, triggers and savings.'**
  String get remWeeklyBody;

  /// No description provided for @notifChannel.
  ///
  /// In en, this message translates to:
  /// **'Daily support'**
  String get notifChannel;

  /// No description provided for @notifChannelDesc.
  ///
  /// In en, this message translates to:
  /// **'Reminders and support in hard moments'**
  String get notifChannelDesc;

  /// No description provided for @mt1t.
  ///
  /// In en, this message translates to:
  /// **'Stress is the main risk'**
  String get mt1t;

  /// No description provided for @mt1b.
  ///
  /// In en, this message translates to:
  /// **'After 3 months, slips most often happen because of stress. Have 2–3 safe ways to unwind: a walk, breathing, a call.'**
  String get mt1b;

  /// No description provided for @mt2t.
  ///
  /// In en, this message translates to:
  /// **'Not \"just one for the taste\"'**
  String get mt2t;

  /// No description provided for @mt2b.
  ///
  /// In en, this message translates to:
  /// **'One cigarette almost always brings the habit back. The decision \"I don\'t smoke\" is easier than \"how much is too much\".'**
  String get mt2b;

  /// No description provided for @mt3t.
  ///
  /// In en, this message translates to:
  /// **'Keep health milestones in sight'**
  String get mt3t;

  /// No description provided for @mt3b.
  ///
  /// In en, this message translates to:
  /// **'Open the Health section once a week: visible progress sustains motivation better than willpower.'**
  String get mt3b;

  /// No description provided for @mt4t.
  ///
  /// In en, this message translates to:
  /// **'Keep moving'**
  String get mt4t;

  /// No description provided for @mt4b.
  ///
  /// In en, this message translates to:
  /// **'Regular activity reduces cravings and helps avoid weight gain, a common reason for going back to smoking.'**
  String get mt4b;

  /// No description provided for @pfWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly summary'**
  String get pfWeekly;

  /// No description provided for @pfWidgets.
  ///
  /// In en, this message translates to:
  /// **'Widgets and Apple Watch'**
  String get pfWidgets;

  /// No description provided for @pfHealth.
  ///
  /// In en, this message translates to:
  /// **'Health metrics'**
  String get pfHealth;

  /// No description provided for @pwTitle.
  ///
  /// In en, this message translates to:
  /// **'More support when you need it'**
  String get pwTitle;

  /// No description provided for @pwFreeForever.
  ///
  /// In en, this message translates to:
  /// **'SOS, the counter, the diary and reminders stay free forever.'**
  String get pwFreeForever;

  /// No description provided for @pwFeatureIncluded.
  ///
  /// In en, this message translates to:
  /// **'\"{feature}\" is part of the subscription. SOS, the counter, the diary and reminders stay free.'**
  String pwFeatureIncluded(String feature);

  /// No description provided for @pwIncluded.
  ///
  /// In en, this message translates to:
  /// **'What\'s included'**
  String get pwIncluded;

  /// No description provided for @pwStoreDown.
  ///
  /// In en, this message translates to:
  /// **'The store is unavailable right now. Try again later.'**
  String get pwStoreDown;

  /// No description provided for @pwRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore purchases'**
  String get pwRestore;

  /// No description provided for @pwPending.
  ///
  /// In en, this message translates to:
  /// **'Payment is waiting for confirmation. NoSmoke+ turns on as soon as it goes through.'**
  String get pwPending;

  /// No description provided for @pwBuyFailed.
  ///
  /// In en, this message translates to:
  /// **'The purchase did not go through. Try again later.'**
  String get pwBuyFailed;

  /// No description provided for @pwRestoreNone.
  ///
  /// In en, this message translates to:
  /// **'No active subscription found for this account.'**
  String get pwRestoreNone;

  /// No description provided for @wgSoon.
  ///
  /// In en, this message translates to:
  /// **'Starting soon'**
  String get wgSoon;

  /// No description provided for @wgSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved: {amount}'**
  String wgSaved(String amount);

  /// No description provided for @wgDays.
  ///
  /// In en, this message translates to:
  /// **'Days in the program: {n}'**
  String wgDays(int n);

  /// No description provided for @cmAsk.
  ///
  /// In en, this message translates to:
  /// **'Ask for support'**
  String get cmAsk;

  /// No description provided for @cmAskBody.
  ///
  /// In en, this message translates to:
  /// **'Share your progress with friends and family. Their support helps you stay on track.'**
  String get cmAskBody;

  /// No description provided for @cmShareProgress.
  ///
  /// In en, this message translates to:
  /// **'Share my progress'**
  String get cmShareProgress;

  /// No description provided for @cmTips.
  ///
  /// In en, this message translates to:
  /// **'Tips'**
  String get cmTips;

  /// No description provided for @cmLovedTitle.
  ///
  /// In en, this message translates to:
  /// **'Close ones'**
  String get cmLovedTitle;

  /// No description provided for @cmLovedBody.
  ///
  /// In en, this message translates to:
  /// **'Invite someone close: they\'ll see your smoke-free days and can send encouragement. Or become a supporter for a friend. This needs a server.'**
  String get cmLovedBody;

  /// No description provided for @cmSosAt.
  ///
  /// In en, this message translates to:
  /// **'{nick} pressed SOS {when}'**
  String cmSosAt(String nick, String when);

  /// No description provided for @cmSosBody.
  ///
  /// In en, this message translates to:
  /// **'A good time to send a few warm words.'**
  String get cmSosBody;

  /// No description provided for @cmMyLoved.
  ///
  /// In en, this message translates to:
  /// **'My close ones'**
  String get cmMyLoved;

  /// No description provided for @cmPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Close ones only see smoke-free days and days in the program. Money, slips and the diary are not shared.'**
  String get cmPrivacy;

  /// No description provided for @cmNoOne.
  ///
  /// In en, this message translates to:
  /// **'No one yet. Invite someone with a code.'**
  String get cmNoOne;

  /// No description provided for @cmSince.
  ///
  /// In en, this message translates to:
  /// **'Since {date}'**
  String cmSince(String date);

  /// No description provided for @cmDisconnect.
  ///
  /// In en, this message translates to:
  /// **'Disconnect {nick}'**
  String cmDisconnect(String nick);

  /// No description provided for @cmInvite.
  ///
  /// In en, this message translates to:
  /// **'Invite someone close'**
  String get cmInvite;

  /// No description provided for @cmISupport.
  ///
  /// In en, this message translates to:
  /// **'I support'**
  String get cmISupport;

  /// No description provided for @cmFriendStats.
  ///
  /// In en, this message translates to:
  /// **'{free} smoke-free · {prog} in the program'**
  String cmFriendStats(String free, String prog);

  /// No description provided for @cmCheer.
  ///
  /// In en, this message translates to:
  /// **'Cheer on'**
  String get cmCheer;

  /// No description provided for @cmEnterCode.
  ///
  /// In en, this message translates to:
  /// **'Enter a friend\'s code'**
  String get cmEnterCode;

  /// No description provided for @cmInviteCode.
  ///
  /// In en, this message translates to:
  /// **'Invite code'**
  String get cmInviteCode;

  /// No description provided for @cmInviteCodeSub.
  ///
  /// In en, this message translates to:
  /// **'Valid for 7 days and works for one person.'**
  String get cmInviteCodeSub;

  /// No description provided for @cmSendCode.
  ///
  /// In en, this message translates to:
  /// **'Send code'**
  String get cmSendCode;

  /// No description provided for @cmInviteText.
  ///
  /// In en, this message translates to:
  /// **'I\'m quitting smoking and asking you to support me. Install NoSmoke, open \"Community → Support → Enter a friend\'s code\" and enter the code: {code}'**
  String cmInviteText(String code);

  /// No description provided for @cmNowSupporting.
  ///
  /// In en, this message translates to:
  /// **'You\'re now supporting: {nick}'**
  String cmNowSupporting(String nick);

  /// No description provided for @cmFriendCode.
  ///
  /// In en, this message translates to:
  /// **'Friend\'s code'**
  String get cmFriendCode;

  /// No description provided for @cmFriendCodeSub.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6 characters from the invitation.'**
  String get cmFriendCodeSub;

  /// No description provided for @cmConnect.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get cmConnect;

  /// No description provided for @cmSent.
  ///
  /// In en, this message translates to:
  /// **'Message sent'**
  String get cmSent;

  /// No description provided for @cmCheerTitle.
  ///
  /// In en, this message translates to:
  /// **'Cheer on: {nick}'**
  String cmCheerTitle(String nick);

  /// No description provided for @cmDaysFree.
  ///
  /// In en, this message translates to:
  /// **'{n} smoke-free'**
  String cmDaysFree(String n);

  /// No description provided for @cmOrWrite.
  ///
  /// In en, this message translates to:
  /// **'OR WRITE YOUR OWN'**
  String get cmOrWrite;

  /// No description provided for @cmSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get cmSend;

  /// No description provided for @cmFeedTitle.
  ///
  /// In en, this message translates to:
  /// **'Community feed'**
  String get cmFeedTitle;

  /// No description provided for @cmFeedBody.
  ///
  /// In en, this message translates to:
  /// **'People here share wins anonymously and support each other. The feed works through a server: connect it and it will appear.'**
  String get cmFeedBody;

  /// No description provided for @cmYouAre.
  ///
  /// In en, this message translates to:
  /// **'You: {nick}'**
  String cmYouAre(String nick);

  /// No description provided for @cmWrite.
  ///
  /// In en, this message translates to:
  /// **'Write'**
  String get cmWrite;

  /// No description provided for @cmRules.
  ///
  /// In en, this message translates to:
  /// **'Anonymous. No links or insults. Violations can be hidden with a report.'**
  String get cmRules;

  /// No description provided for @retry2.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry2;

  /// No description provided for @cmQuiet.
  ///
  /// In en, this message translates to:
  /// **'Quiet so far. Be the first: share how your day is going.'**
  String get cmQuiet;

  /// No description provided for @cmFeed.
  ///
  /// In en, this message translates to:
  /// **'Feed'**
  String get cmFeed;

  /// No description provided for @cmPostActions.
  ///
  /// In en, this message translates to:
  /// **'Post actions'**
  String get cmPostActions;

  /// No description provided for @cmReport.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get cmReport;

  /// No description provided for @cmNewPost.
  ///
  /// In en, this message translates to:
  /// **'New post'**
  String get cmNewPost;

  /// No description provided for @cmNewPostSub.
  ///
  /// In en, this message translates to:
  /// **'Everyone will see it. Don\'t write personal data.'**
  String get cmNewPostSub;

  /// No description provided for @cmPostHint.
  ///
  /// In en, this message translates to:
  /// **'How is your smoke-free day going?'**
  String get cmPostHint;

  /// No description provided for @cmPublish.
  ///
  /// In en, this message translates to:
  /// **'Publish'**
  String get cmPublish;

  /// No description provided for @cmComments.
  ///
  /// In en, this message translates to:
  /// **'Comments'**
  String get cmComments;

  /// No description provided for @cmNoComments.
  ///
  /// In en, this message translates to:
  /// **'No comments yet.'**
  String get cmNoComments;

  /// No description provided for @cmCommentHint.
  ///
  /// In en, this message translates to:
  /// **'Write a kind word'**
  String get cmCommentHint;

  /// No description provided for @cmTitle.
  ///
  /// In en, this message translates to:
  /// **'Community'**
  String get cmTitle;

  /// No description provided for @cmTabChallenges.
  ///
  /// In en, this message translates to:
  /// **'Rewards'**
  String get cmTabChallenges;

  /// No description provided for @cmTabFeed.
  ///
  /// In en, this message translates to:
  /// **'Feed'**
  String get cmTabFeed;

  /// No description provided for @cmTabSupport.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get cmTabSupport;

  /// No description provided for @cmConnectServer.
  ///
  /// In en, this message translates to:
  /// **'Connect server'**
  String get cmConnectServer;

  /// No description provided for @tip1t.
  ///
  /// In en, this message translates to:
  /// **'Cravings pass on their own'**
  String get tip1t;

  /// No description provided for @tip1b.
  ///
  /// In en, this message translates to:
  /// **'A sharp craving lasts 3–5 minutes. Wait it out: drink water, breathe, keep your hands busy. The SOS button on the home screen will help.'**
  String get tip1b;

  /// No description provided for @tip2t.
  ///
  /// In en, this message translates to:
  /// **'Tell the people close to you'**
  String get tip2t;

  /// No description provided for @tip2b.
  ///
  /// In en, this message translates to:
  /// **'People who share their plan with friends or family are more likely to see it through. Share your progress and ask for support.'**
  String get tip2b;

  /// No description provided for @tip3t.
  ///
  /// In en, this message translates to:
  /// **'Know your triggers'**
  String get tip3t;

  /// No description provided for @tip3b.
  ///
  /// In en, this message translates to:
  /// **'Coffee, stress, alcohol, smoke breaks with company. Keep the diary and the app will show when risky times are coming.'**
  String get tip3b;

  /// No description provided for @tip4t.
  ///
  /// In en, this message translates to:
  /// **'Replace the ritual'**
  String get tip4t;

  /// No description provided for @tip4b.
  ///
  /// In en, this message translates to:
  /// **'The habit lives on ritual. Where you\'d smoke, do something else: a walk, tea, a few breaths by the window.'**
  String get tip4b;

  /// No description provided for @tip5t.
  ///
  /// In en, this message translates to:
  /// **'A slip is not a failure'**
  String get tip5t;

  /// No description provided for @tip5b.
  ///
  /// In en, this message translates to:
  /// **'Most people don\'t quit on the first try. Log the slip, understand the cause and keep going. Your progress is not reset.'**
  String get tip5b;

  /// No description provided for @tip6t.
  ///
  /// In en, this message translates to:
  /// **'Talk to a doctor'**
  String get tip6t;

  /// No description provided for @tip6b.
  ///
  /// In en, this message translates to:
  /// **'Nicotine replacement therapy and a doctor\'s advice noticeably improve your chances, especially after many years of smoking.'**
  String get tip6b;

  /// No description provided for @shSoon.
  ///
  /// In en, this message translates to:
  /// **'I\'ve decided to quit smoking and I\'m starting soon. Support me!'**
  String get shSoon;

  /// No description provided for @shDays.
  ///
  /// In en, this message translates to:
  /// **'I haven\'t smoked for {n, plural, one{{n} day} other{{n} days}}!'**
  String shDays(int n);

  /// No description provided for @shOnWay.
  ///
  /// In en, this message translates to:
  /// **'I\'m quitting smoking and I\'m already {n, plural, one{{n} day} other{{n} days}} into the journey!'**
  String shOnWay(int n);

  /// No description provided for @shStats.
  ///
  /// In en, this message translates to:
  /// **'Cigarettes not smoked: {n}, saved: {amount}.'**
  String shStats(int n, String amount);

  /// No description provided for @shAsk.
  ///
  /// In en, this message translates to:
  /// **'Support me, it matters to me.'**
  String get shAsk;

  /// No description provided for @anon.
  ///
  /// In en, this message translates to:
  /// **'Anonymous'**
  String get anon;

  /// No description provided for @cheer1.
  ///
  /// In en, this message translates to:
  /// **'You\'re doing great!'**
  String get cheer1;

  /// No description provided for @cheer2.
  ///
  /// In en, this message translates to:
  /// **'I believe in you'**
  String get cheer2;

  /// No description provided for @cheer3.
  ///
  /// In en, this message translates to:
  /// **'I\'m proud of you'**
  String get cheer3;

  /// No description provided for @cheer4.
  ///
  /// In en, this message translates to:
  /// **'Hang in there, the craving will pass'**
  String get cheer4;

  /// No description provided for @cheer5.
  ///
  /// In en, this message translates to:
  /// **'Call me if it\'s hard'**
  String get cheer5;

  /// No description provided for @errInvalidCode.
  ///
  /// In en, this message translates to:
  /// **'Code not found or already used.'**
  String get errInvalidCode;

  /// No description provided for @errExpired.
  ///
  /// In en, this message translates to:
  /// **'The code has expired. Ask for a new one.'**
  String get errExpired;

  /// No description provided for @errOwnCode.
  ///
  /// In en, this message translates to:
  /// **'That\'s your own code.'**
  String get errOwnCode;

  /// No description provided for @errAlreadyLinked.
  ///
  /// In en, this message translates to:
  /// **'You\'re already connected.'**
  String get errAlreadyLinked;

  /// No description provided for @errTooManySupporters.
  ///
  /// In en, this message translates to:
  /// **'This person already has the maximum number of supporters.'**
  String get errTooManySupporters;

  /// No description provided for @errRateLimited.
  ///
  /// In en, this message translates to:
  /// **'Too often. Wait a moment.'**
  String get errRateLimited;

  /// No description provided for @errNetwork.
  ///
  /// In en, this message translates to:
  /// **'No connection to the server.'**
  String get errNetwork;

  /// No description provided for @errGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Try again.'**
  String get errGeneric;

  /// No description provided for @errEmpty.
  ///
  /// In en, this message translates to:
  /// **'Write at least a few words.'**
  String get errEmpty;

  /// No description provided for @errTooLong.
  ///
  /// In en, this message translates to:
  /// **'Too long, shorten the text.'**
  String get errTooLong;

  /// No description provided for @errLinks.
  ///
  /// In en, this message translates to:
  /// **'Links are not allowed in messages.'**
  String get errLinks;

  /// No description provided for @errInappropriate.
  ///
  /// In en, this message translates to:
  /// **'The message breaks community rules.'**
  String get errInappropriate;

  /// No description provided for @srvBadUrl.
  ///
  /// In en, this message translates to:
  /// **'Invalid server address.'**
  String get srvBadUrl;

  /// No description provided for @srvNetwork.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t reach the server.'**
  String get srvNetwork;

  /// No description provided for @srvError.
  ///
  /// In en, this message translates to:
  /// **'The server returned an error.'**
  String get srvError;

  /// No description provided for @srvTitle.
  ///
  /// In en, this message translates to:
  /// **'Community server'**
  String get srvTitle;

  /// No description provided for @srvBody.
  ///
  /// In en, this message translates to:
  /// **'Needed for the feed and close ones. The connection is anonymous.'**
  String get srvBody;

  /// No description provided for @srvHint.
  ///
  /// In en, this message translates to:
  /// **'https://server-address'**
  String get srvHint;

  /// No description provided for @srvConnect.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get srvConnect;

  /// No description provided for @shCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Your progress'**
  String get shCardTitle;

  /// No description provided for @shCardSend.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get shCardSend;

  /// No description provided for @shCardCaption.
  ///
  /// In en, this message translates to:
  /// **'Every smoke-free day counts. #NoSmoke'**
  String get shCardCaption;

  /// No description provided for @shCardRow.
  ///
  /// In en, this message translates to:
  /// **'Share a progress card'**
  String get shCardRow;

  /// No description provided for @shCardRowSub.
  ///
  /// In en, this message translates to:
  /// **'A picture for your story or chat'**
  String get shCardRowSub;

  /// No description provided for @setPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get setPrivacy;

  /// No description provided for @setAnalytics.
  ///
  /// In en, this message translates to:
  /// **'Anonymous usage statistics'**
  String get setAnalytics;

  /// No description provided for @setAnalyticsSub.
  ///
  /// In en, this message translates to:
  /// **'Helps us improve the app: which steps people drop off at, whether SOS helps. No names, no diary, no health data.'**
  String get setAnalyticsSub;

  /// No description provided for @pwLegal.
  ///
  /// In en, this message translates to:
  /// **'Subscription renews automatically at the price shown until you cancel it at least 24 hours before the end of the period. Payment is charged to your store account. You can manage or cancel it in your store account settings.'**
  String get pwLegal;

  /// No description provided for @pwTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms of use'**
  String get pwTerms;

  /// No description provided for @pwPrivacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get pwPrivacyPolicy;

  /// No description provided for @setPrivacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get setPrivacyPolicy;

  /// No description provided for @curSearch.
  ///
  /// In en, this message translates to:
  /// **'Name or code'**
  String get curSearch;

  /// No description provided for @curSuggested.
  ///
  /// In en, this message translates to:
  /// **'Suggested'**
  String get curSuggested;

  /// No description provided for @curAll.
  ///
  /// In en, this message translates to:
  /// **'All currencies'**
  String get curAll;

  /// No description provided for @curUse.
  ///
  /// In en, this message translates to:
  /// **'Use «{value}»'**
  String curUse(String value);

  /// No description provided for @curCustomHint.
  ///
  /// In en, this message translates to:
  /// **'Not in the list? Type its symbol or code, up to 5 characters.'**
  String get curCustomHint;

  /// No description provided for @curCustomName.
  ///
  /// In en, this message translates to:
  /// **'Your currency'**
  String get curCustomName;

  /// No description provided for @curNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing found. Use a shorter symbol or code, up to 5 characters.'**
  String get curNothing;

  /// No description provided for @curChoose.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get curChoose;

  /// No description provided for @spanDHM.
  ///
  /// In en, this message translates to:
  /// **'{d}d {h}h {m}m'**
  String spanDHM(int d, int h, String m);

  /// No description provided for @spanHM.
  ///
  /// In en, this message translates to:
  /// **'{h}h {m}m'**
  String spanHM(int h, String m);

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @yesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yesterday;

  /// No description provided for @progStreakNow.
  ///
  /// In en, this message translates to:
  /// **'Current streak: {span}'**
  String progStreakNow(String span);

  /// No description provided for @progBest.
  ///
  /// In en, this message translates to:
  /// **' · best streak: {n} {unit}'**
  String progBest(int n, String unit);

  /// No description provided for @onbPriceNeeded.
  ///
  /// In en, this message translates to:
  /// **'Enter the pack price and currency to continue'**
  String get onbPriceNeeded;

  /// No description provided for @sosPassesIn.
  ///
  /// In en, this message translates to:
  /// **'The craving will ease in {time}'**
  String sosPassesIn(String time);

  /// No description provided for @sosLogTitle.
  ///
  /// In en, this message translates to:
  /// **'The craving has passed'**
  String get sosLogTitle;

  /// No description provided for @sosLogBody.
  ///
  /// In en, this message translates to:
  /// **'Note what triggered it and what helped. This is how the app finds your patterns.'**
  String get sosLogBody;

  /// No description provided for @setCigsPerDay.
  ///
  /// In en, this message translates to:
  /// **'Cigarettes a day'**
  String get setCigsPerDay;

  /// No description provided for @setPackPrice.
  ///
  /// In en, this message translates to:
  /// **'Pack price'**
  String get setPackPrice;

  /// No description provided for @setCigsPerPack.
  ///
  /// In en, this message translates to:
  /// **'Cigarettes per pack'**
  String get setCigsPerPack;

  /// No description provided for @setPlanFooter.
  ///
  /// In en, this message translates to:
  /// **'Changes recalculate savings and health milestones.'**
  String get setPlanFooter;

  /// No description provided for @healthReachedOn.
  ///
  /// In en, this message translates to:
  /// **'Reached {date}'**
  String healthReachedOn(String date);

  /// No description provided for @onbProp1.
  ///
  /// In en, this message translates to:
  /// **'Help the moment a craving hits: SOS and breathing'**
  String get onbProp1;

  /// No description provided for @onbProp2.
  ///
  /// In en, this message translates to:
  /// **'How much money and health you get back'**
  String get onbProp2;

  /// No description provided for @onbProp3.
  ///
  /// In en, this message translates to:
  /// **'Everything stays on your phone'**
  String get onbProp3;

  /// No description provided for @onbOwnWordsHint.
  ///
  /// In en, this message translates to:
  /// **'For example: I want to run in the morning without gasping'**
  String get onbOwnWordsHint;

  /// No description provided for @onbCostNow.
  ///
  /// In en, this message translates to:
  /// **'Right now cigarettes cost you'**
  String get onbCostNow;

  /// No description provided for @onbPerMonth.
  ///
  /// In en, this message translates to:
  /// **'{amount} a month'**
  String onbPerMonth(String amount);

  /// No description provided for @tomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get tomorrow;

  /// No description provided for @onbOtherDate.
  ///
  /// In en, this message translates to:
  /// **'Pick a date'**
  String get onbOtherDate;

  /// No description provided for @onbSchedule.
  ///
  /// In en, this message translates to:
  /// **'Daily limit by week: {schedule}'**
  String onbSchedule(String schedule);

  /// No description provided for @onbYearSaved.
  ///
  /// In en, this message translates to:
  /// **'You\'ll save in a year'**
  String get onbYearSaved;

  /// No description provided for @onbFirstWin.
  ///
  /// In en, this message translates to:
  /// **'First win in {time}'**
  String onbFirstWin(String time);

  /// No description provided for @onbStartWhen.
  ///
  /// In en, this message translates to:
  /// **'When do we start?'**
  String get onbStartWhen;

  /// No description provided for @yearsUnit.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, one{year} other{years}}'**
  String yearsUnit(int n);

  /// No description provided for @stepLess.
  ///
  /// In en, this message translates to:
  /// **'Less'**
  String get stepLess;

  /// No description provided for @stepMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get stepMore;

  /// No description provided for @wrCardCaption.
  ///
  /// In en, this message translates to:
  /// **'My smoke-free week. #NoSmoke'**
  String get wrCardCaption;

  /// No description provided for @pfCraving.
  ///
  /// In en, this message translates to:
  /// **'Detailed craving insights'**
  String get pfCraving;

  /// No description provided for @caRow.
  ///
  /// In en, this message translates to:
  /// **'Detailed insights'**
  String get caRow;

  /// No description provided for @caRowSub.
  ///
  /// In en, this message translates to:
  /// **'When cravings hit hardest and what helps you'**
  String get caRowSub;

  /// No description provided for @caTitle.
  ///
  /// In en, this message translates to:
  /// **'Craving insights'**
  String get caTitle;

  /// No description provided for @caNeedMore.
  ///
  /// In en, this message translates to:
  /// **'Log {n} more and you\'ll see a map of your risky hours and what works for you.'**
  String caNeedMore(int n);

  /// No description provided for @caCravings.
  ///
  /// In en, this message translates to:
  /// **'Cravings logged'**
  String get caCravings;

  /// No description provided for @caPassed.
  ///
  /// In en, this message translates to:
  /// **'Got through'**
  String get caPassed;

  /// No description provided for @caMap.
  ///
  /// In en, this message translates to:
  /// **'When cravings hit'**
  String get caMap;

  /// No description provided for @caNight.
  ///
  /// In en, this message translates to:
  /// **'Night'**
  String get caNight;

  /// No description provided for @caMorning.
  ///
  /// In en, this message translates to:
  /// **'Morning'**
  String get caMorning;

  /// No description provided for @caDay.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get caDay;

  /// No description provided for @caEvening.
  ///
  /// In en, this message translates to:
  /// **'Evening'**
  String get caEvening;

  /// No description provided for @caRiskiest.
  ///
  /// In en, this message translates to:
  /// **'Riskiest time: {when}. Plan something for that time in advance.'**
  String caRiskiest(String when);

  /// No description provided for @caMapEmpty.
  ///
  /// In en, this message translates to:
  /// **'No clear risky time yet: cravings are spread evenly.'**
  String get caMapEmpty;

  /// No description provided for @caTriggers.
  ///
  /// In en, this message translates to:
  /// **'Triggers'**
  String get caTriggers;

  /// No description provided for @caTriggerSub.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, one{{n} time} other{{n} times}} · got through {pct}% · strength {s}'**
  String caTriggerSub(int n, int pct, String s);

  /// No description provided for @caHardest.
  ///
  /// In en, this message translates to:
  /// **'“{trigger}” is your toughest trigger. Decide in advance what you\'ll do instead of smoking.'**
  String caHardest(String trigger);

  /// No description provided for @caHelpers.
  ///
  /// In en, this message translates to:
  /// **'What helps you'**
  String get caHelpers;

  /// No description provided for @caHelperTimes.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, one{{n} time} other{{n} times}}'**
  String caHelperTimes(int n);

  /// No description provided for @caNoHelpers.
  ///
  /// In en, this message translates to:
  /// **'After SOS, note what helped and your personal recipe will appear here.'**
  String get caNoHelpers;

  /// No description provided for @caTrend.
  ///
  /// In en, this message translates to:
  /// **'Trend'**
  String get caTrend;

  /// No description provided for @caThisWeek.
  ///
  /// In en, this message translates to:
  /// **'Last 7 days'**
  String get caThisWeek;

  /// No description provided for @caLastWeek.
  ///
  /// In en, this message translates to:
  /// **'The 7 days before'**
  String get caLastWeek;

  /// No description provided for @caWeekValue.
  ///
  /// In en, this message translates to:
  /// **'{n} · strength {s}'**
  String caWeekValue(int n, String s);

  /// No description provided for @caTrendDown.
  ///
  /// In en, this message translates to:
  /// **'Fewer cravings. That\'s how it should go: each week gets easier.'**
  String get caTrendDown;

  /// No description provided for @caTrendUp.
  ///
  /// In en, this message translates to:
  /// **'More cravings. Stress or holidays can do that: check which trigger grew.'**
  String get caTrendUp;

  /// No description provided for @caTrendSame.
  ///
  /// In en, this message translates to:
  /// **'Cravings are holding steady.'**
  String get caTrendSame;

  /// No description provided for @pfPlans.
  ///
  /// In en, this message translates to:
  /// **'If–then plans'**
  String get pfPlans;

  /// No description provided for @plTitle.
  ///
  /// In en, this message translates to:
  /// **'If–then plans'**
  String get plTitle;

  /// No description provided for @plRowSub.
  ///
  /// In en, this message translates to:
  /// **'Decide in advance what you\'ll do instead of smoking'**
  String get plRowSub;

  /// No description provided for @plIntro.
  ///
  /// In en, this message translates to:
  /// **'Decide in advance what you\'ll do when a trigger hits. A ready plan almost runs itself: no need to think in the moment. We\'ll remind you of it before your risky hour.'**
  String get plIntro;

  /// No description provided for @plNone.
  ///
  /// In en, this message translates to:
  /// **'No plan'**
  String get plNone;

  /// No description provided for @plIf.
  ///
  /// In en, this message translates to:
  /// **'If {trigger}…'**
  String plIf(String trigger);

  /// No description provided for @plThen.
  ///
  /// In en, this message translates to:
  /// **'…then I\'ll'**
  String get plThen;

  /// No description provided for @plOwn.
  ///
  /// In en, this message translates to:
  /// **'In your own words'**
  String get plOwn;

  /// No description provided for @plOwnHint.
  ///
  /// In en, this message translates to:
  /// **'E.g. step outside without a cigarette'**
  String get plOwnHint;

  /// No description provided for @plDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete plan'**
  String get plDelete;

  /// No description provided for @plIfThen.
  ///
  /// In en, this message translates to:
  /// **'If {trigger}: {action}'**
  String plIfThen(String trigger, String action);

  /// No description provided for @plSosHeader.
  ///
  /// In en, this message translates to:
  /// **'Your plan'**
  String get plSosHeader;

  /// No description provided for @riskYourPlan.
  ///
  /// In en, this message translates to:
  /// **'Your plan: {action}.'**
  String riskYourPlan(String action);

  /// No description provided for @plCount.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, one{{n} plan} other{{n} plans}}'**
  String plCount(int n);

  /// No description provided for @pfGoals.
  ///
  /// In en, this message translates to:
  /// **'Multiple savings goals'**
  String get pfGoals;

  /// No description provided for @goalsTitle.
  ///
  /// In en, this message translates to:
  /// **'My goals'**
  String get goalsTitle;

  /// No description provided for @goalsAll.
  ///
  /// In en, this message translates to:
  /// **'All goals and purchases'**
  String get goalsAll;

  /// No description provided for @goalsAllSub.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, one{{n} more goal in the queue} other{{n} more goals in the queue}}'**
  String goalsAllSub(int n);

  /// No description provided for @goalsIntro.
  ///
  /// In en, this message translates to:
  /// **'Savings fill your goals in order: the first one, then the next.'**
  String get goalsIntro;

  /// No description provided for @goalsQueue.
  ///
  /// In en, this message translates to:
  /// **'Saving for'**
  String get goalsQueue;

  /// No description provided for @goalsAdd.
  ///
  /// In en, this message translates to:
  /// **'New goal'**
  String get goalsAdd;

  /// No description provided for @goalsBought.
  ///
  /// In en, this message translates to:
  /// **'Bought with your savings'**
  String get goalsBought;

  /// No description provided for @goalsBoughtOn.
  ///
  /// In en, this message translates to:
  /// **'{amount} · {date}'**
  String goalsBoughtOn(String amount, String date);

  /// No description provided for @goalsSpent.
  ///
  /// In en, this message translates to:
  /// **'You\'ve already spent {amount} on yourself instead of cigarettes.'**
  String goalsSpent(String amount);

  /// No description provided for @goalsFree.
  ///
  /// In en, this message translates to:
  /// **'Not assigned yet: {amount}'**
  String goalsFree(String amount);

  /// No description provided for @goalsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No goals yet. What do you want to spend your savings on?'**
  String get goalsEmpty;

  /// No description provided for @goalBuy.
  ///
  /// In en, this message translates to:
  /// **'Mark as bought'**
  String get goalBuy;

  /// No description provided for @goalFirst.
  ///
  /// In en, this message translates to:
  /// **'Save for this first'**
  String get goalFirst;

  /// No description provided for @goalReachedBuy.
  ///
  /// In en, this message translates to:
  /// **'Goal reached! Mark it as bought when you buy it.'**
  String get goalReachedBuy;

  /// No description provided for @pfVoice.
  ///
  /// In en, this message translates to:
  /// **'Voice message to yourself'**
  String get pfVoice;

  /// No description provided for @vcRow.
  ///
  /// In en, this message translates to:
  /// **'A voice message to yourself'**
  String get vcRow;

  /// No description provided for @vcRowSub.
  ///
  /// In en, this message translates to:
  /// **'Record it in a calm moment, play it when it\'s hard'**
  String get vcRowSub;

  /// No description provided for @vcTitle.
  ///
  /// In en, this message translates to:
  /// **'Message to yourself'**
  String get vcTitle;

  /// No description provided for @vcIntro.
  ///
  /// In en, this message translates to:
  /// **'Record 30–60 seconds: why you\'re quitting and what you\'ll tell yourself when it\'s hard. It will be in SOS. Your own voice works better than anyone\'s advice.'**
  String get vcIntro;

  /// No description provided for @vcRecord.
  ///
  /// In en, this message translates to:
  /// **'Record'**
  String get vcRecord;

  /// No description provided for @vcRerecord.
  ///
  /// In en, this message translates to:
  /// **'Record again'**
  String get vcRerecord;

  /// No description provided for @vcStopRec.
  ///
  /// In en, this message translates to:
  /// **'Stop recording'**
  String get vcStopRec;

  /// No description provided for @vcRecording.
  ///
  /// In en, this message translates to:
  /// **'Recording · {time}'**
  String vcRecording(String time);

  /// No description provided for @vcMax.
  ///
  /// In en, this message translates to:
  /// **'Up to {n} seconds.'**
  String vcMax(int n);

  /// No description provided for @vcListen.
  ///
  /// In en, this message translates to:
  /// **'Listen to yourself · {time}'**
  String vcListen(String time);

  /// No description provided for @vcStopPlay.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get vcStopPlay;

  /// No description provided for @vcDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete message'**
  String get vcDelete;

  /// No description provided for @vcRecordedOn.
  ///
  /// In en, this message translates to:
  /// **'Recorded: {date}'**
  String vcRecordedOn(String date);

  /// No description provided for @vcNoMic.
  ///
  /// In en, this message translates to:
  /// **'No microphone access. Allow it in your phone settings: Settings → NoSmoke → Microphone.'**
  String get vcNoMic;

  /// No description provided for @pfSos.
  ///
  /// In en, this message translates to:
  /// **'Breathing techniques and your own SOS tips'**
  String get pfSos;

  /// No description provided for @brCalm.
  ///
  /// In en, this message translates to:
  /// **'Calm'**
  String get brCalm;

  /// No description provided for @brBox.
  ///
  /// In en, this message translates to:
  /// **'Box'**
  String get brBox;

  /// No description provided for @brRelax.
  ///
  /// In en, this message translates to:
  /// **'4-7-8'**
  String get brRelax;

  /// No description provided for @brHold.
  ///
  /// In en, this message translates to:
  /// **'Hold'**
  String get brHold;

  /// No description provided for @brCalmSub.
  ///
  /// In en, this message translates to:
  /// **'In for 4 s, out for 6 s. A long exhale calms you down.'**
  String get brCalmSub;

  /// No description provided for @brBoxSub.
  ///
  /// In en, this message translates to:
  /// **'In, hold, out, hold, 4 s each. Helps you focus.'**
  String get brBoxSub;

  /// No description provided for @brRelaxSub.
  ///
  /// In en, this message translates to:
  /// **'In 4 s, hold 7 s, out 8 s. Helps you relax.'**
  String get brRelaxSub;

  /// No description provided for @sosSetRow.
  ///
  /// In en, this message translates to:
  /// **'SOS: breathing and your own tips'**
  String get sosSetRow;

  /// No description provided for @sosSetTitle.
  ///
  /// In en, this message translates to:
  /// **'SOS settings'**
  String get sosSetTitle;

  /// No description provided for @sosSetBreath.
  ///
  /// In en, this message translates to:
  /// **'Breathing technique'**
  String get sosSetBreath;

  /// No description provided for @sosSetTips.
  ///
  /// In en, this message translates to:
  /// **'My tips'**
  String get sosSetTips;

  /// No description provided for @sosSetTipsFooter.
  ///
  /// In en, this message translates to:
  /// **'They\'ll come first in “What to do instead”. What works for you?'**
  String get sosSetTipsFooter;

  /// No description provided for @sosSetTipHint.
  ///
  /// In en, this message translates to:
  /// **'E.g. eat an apple'**
  String get sosSetTipHint;

  /// No description provided for @sosSetTipAdd.
  ///
  /// In en, this message translates to:
  /// **'Add a tip'**
  String get sosSetTipAdd;

  /// No description provided for @setPersonal.
  ///
  /// In en, this message translates to:
  /// **'Make it yours'**
  String get setPersonal;

  /// No description provided for @sosHealthRow.
  ///
  /// In en, this message translates to:
  /// **'Log breathing to Health'**
  String get sosHealthRow;

  /// No description provided for @sosHealthFooter.
  ///
  /// In en, this message translates to:
  /// **'Time in SOS goes to Apple Health as Mindful Minutes if SOS was open for at least 30 seconds.'**
  String get sosHealthFooter;

  /// No description provided for @pfDoctor.
  ///
  /// In en, this message translates to:
  /// **'Doctor report (PDF)'**
  String get pfDoctor;

  /// No description provided for @drRow.
  ///
  /// In en, this message translates to:
  /// **'Report for your doctor (PDF)'**
  String get drRow;

  /// No description provided for @drRowSub.
  ///
  /// In en, this message translates to:
  /// **'History, slips, cravings and triggers for your visit'**
  String get drRowSub;

  /// No description provided for @drTitle.
  ///
  /// In en, this message translates to:
  /// **'Report for your doctor'**
  String get drTitle;

  /// No description provided for @drSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Quitting smoking summary'**
  String get drSubtitle;

  /// No description provided for @drCreated.
  ///
  /// In en, this message translates to:
  /// **'Created: {date}'**
  String drCreated(String date);

  /// No description provided for @drBefore.
  ///
  /// In en, this message translates to:
  /// **'Smoking before quitting'**
  String get drBefore;

  /// No description provided for @drYears.
  ///
  /// In en, this message translates to:
  /// **'Years of smoking'**
  String get drYears;

  /// No description provided for @drPerDay.
  ///
  /// In en, this message translates to:
  /// **'Cigarettes per day'**
  String get drPerDay;

  /// No description provided for @drMode.
  ///
  /// In en, this message translates to:
  /// **'Way of quitting'**
  String get drMode;

  /// No description provided for @drStart.
  ///
  /// In en, this message translates to:
  /// **'Quit date'**
  String get drStart;

  /// No description provided for @drProgress.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get drProgress;

  /// No description provided for @drCleanDays.
  ///
  /// In en, this message translates to:
  /// **'Smoke-free days'**
  String get drCleanDays;

  /// No description provided for @drStreak.
  ///
  /// In en, this message translates to:
  /// **'Current smoke-free streak'**
  String get drStreak;

  /// No description provided for @drBest.
  ///
  /// In en, this message translates to:
  /// **'Longest streak'**
  String get drBest;

  /// No description provided for @drAvoided.
  ///
  /// In en, this message translates to:
  /// **'Cigarettes not smoked'**
  String get drAvoided;

  /// No description provided for @drSmokedWeek.
  ///
  /// In en, this message translates to:
  /// **'Smoked by plan, daily average over 7 days'**
  String get drSmokedWeek;

  /// No description provided for @drRelapses.
  ///
  /// In en, this message translates to:
  /// **'Slips'**
  String get drRelapses;

  /// No description provided for @drRelTotal.
  ///
  /// In en, this message translates to:
  /// **'Slips since the start'**
  String get drRelTotal;

  /// No description provided for @drRelRecent.
  ///
  /// In en, this message translates to:
  /// **'Slips in the last {n} days'**
  String drRelRecent(int n);

  /// No description provided for @drRelCigs.
  ///
  /// In en, this message translates to:
  /// **'Smoked in slips over {n} days'**
  String drRelCigs(int n);

  /// No description provided for @drRelLast.
  ///
  /// In en, this message translates to:
  /// **'Last slip'**
  String get drRelLast;

  /// No description provided for @drCravings.
  ///
  /// In en, this message translates to:
  /// **'Cravings (last {n} days)'**
  String drCravings(int n);

  /// No description provided for @drCravCount.
  ///
  /// In en, this message translates to:
  /// **'Cravings logged'**
  String get drCravCount;

  /// No description provided for @drCravPassed.
  ///
  /// In en, this message translates to:
  /// **'Got through without smoking'**
  String get drCravPassed;

  /// No description provided for @drCravStrength.
  ///
  /// In en, this message translates to:
  /// **'Average strength (1–5)'**
  String get drCravStrength;

  /// No description provided for @drCravTriggers.
  ///
  /// In en, this message translates to:
  /// **'Common triggers'**
  String get drCravTriggers;

  /// No description provided for @drCravWhen.
  ///
  /// In en, this message translates to:
  /// **'Cravings peak'**
  String get drCravWhen;

  /// No description provided for @drNote.
  ///
  /// In en, this message translates to:
  /// **'Created by the NoSmoke app from the user\'s own logs. This is not a medical document.'**
  String get drNote;

  /// No description provided for @drShareText.
  ///
  /// In en, this message translates to:
  /// **'My quit-smoking report from NoSmoke'**
  String get drShareText;

  /// No description provided for @pfAppearance.
  ///
  /// In en, this message translates to:
  /// **'App themes and icons'**
  String get pfAppearance;

  /// No description provided for @apRow.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get apRow;

  /// No description provided for @apTitle.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get apTitle;

  /// No description provided for @apTheme.
  ///
  /// In en, this message translates to:
  /// **'Color theme'**
  String get apTheme;

  /// No description provided for @apIcon.
  ///
  /// In en, this message translates to:
  /// **'App icon'**
  String get apIcon;

  /// No description provided for @apPaper.
  ///
  /// In en, this message translates to:
  /// **'Paper'**
  String get apPaper;

  /// No description provided for @apStone.
  ///
  /// In en, this message translates to:
  /// **'Stone'**
  String get apStone;

  /// No description provided for @apSage.
  ///
  /// In en, this message translates to:
  /// **'Sage'**
  String get apSage;

  /// No description provided for @apSky.
  ///
  /// In en, this message translates to:
  /// **'Sky'**
  String get apSky;

  /// No description provided for @apIconClassic.
  ///
  /// In en, this message translates to:
  /// **'Classic'**
  String get apIconClassic;

  /// No description provided for @apIconGraphite.
  ///
  /// In en, this message translates to:
  /// **'Graphite'**
  String get apIconGraphite;

  /// No description provided for @apIconOcean.
  ///
  /// In en, this message translates to:
  /// **'Ocean'**
  String get apIconOcean;

  /// No description provided for @apIconViolet.
  ///
  /// In en, this message translates to:
  /// **'Violet'**
  String get apIconViolet;

  /// No description provided for @apFooter.
  ///
  /// In en, this message translates to:
  /// **'The red SOS button and green success marks stay the same: they show what matters.'**
  String get apFooter;

  /// No description provided for @pfProgram.
  ///
  /// In en, this message translates to:
  /// **'30-day program'**
  String get pfProgram;

  /// No description provided for @pgTitle.
  ///
  /// In en, this message translates to:
  /// **'30-day program'**
  String get pgTitle;

  /// No description provided for @pgDay.
  ///
  /// In en, this message translates to:
  /// **'Day {n} of 30'**
  String pgDay(int n);

  /// No description provided for @pgDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get pgDone;

  /// No description provided for @pgDoneMark.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get pgDoneMark;

  /// No description provided for @pgOpensIn.
  ///
  /// In en, this message translates to:
  /// **'Opens in {n} {unit}'**
  String pgOpensIn(int n, String unit);

  /// No description provided for @pgAll.
  ///
  /// In en, this message translates to:
  /// **'Full program'**
  String get pgAll;

  /// No description provided for @pgProgress.
  ///
  /// In en, this message translates to:
  /// **'{done} of 30 completed'**
  String pgProgress(int done);

  /// No description provided for @pgFinished.
  ///
  /// In en, this message translates to:
  /// **'Program complete! 30 days done.'**
  String get pgFinished;

  /// No description provided for @pgBefore.
  ///
  /// In en, this message translates to:
  /// **'The program starts on your first smoke-free day.'**
  String get pgBefore;

  /// No description provided for @pg1T.
  ///
  /// In en, this message translates to:
  /// **'A clean space'**
  String get pg1T;

  /// No description provided for @pg1B.
  ///
  /// In en, this message translates to:
  /// **'Get rid of everything that reminds you of smoking: lighters, ashtrays, packs in pockets and the car.'**
  String get pg1B;

  /// No description provided for @pg2T.
  ///
  /// In en, this message translates to:
  /// **'Keep water close'**
  String get pg2T;

  /// No description provided for @pg2B.
  ///
  /// In en, this message translates to:
  /// **'Drink 8 glasses of water today. When a craving hits, take a few sips of cold water.'**
  String get pg2B;

  /// No description provided for @pg3T.
  ///
  /// In en, this message translates to:
  /// **'The hardest days'**
  String get pg3T;

  /// No description provided for @pg3B.
  ///
  /// In en, this message translates to:
  /// **'Days 2–3 are usually the hardest as nicotine leaves your body. At the first craving, open SOS and finish the breathing.'**
  String get pg3B;

  /// No description provided for @pg4T.
  ///
  /// In en, this message translates to:
  /// **'A new ritual'**
  String get pg4T;

  /// No description provided for @pg4B.
  ///
  /// In en, this message translates to:
  /// **'Which moment of the day is most tied to smoking? Invent a new ritual for it.'**
  String get pg4B;

  /// No description provided for @pg5T.
  ///
  /// In en, this message translates to:
  /// **'Tell someone'**
  String get pg5T;

  /// No description provided for @pg5B.
  ///
  /// In en, this message translates to:
  /// **'Tell one person you\'re quitting and ask them to support you when it\'s hard.'**
  String get pg5B;

  /// No description provided for @pg6T.
  ///
  /// In en, this message translates to:
  /// **'Move'**
  String get pg6T;

  /// No description provided for @pg6B.
  ///
  /// In en, this message translates to:
  /// **'10 minutes of brisk walking eases cravings. Take a walk instead of a smoke break today.'**
  String get pg6B;

  /// No description provided for @pg7T.
  ///
  /// In en, this message translates to:
  /// **'One week'**
  String get pg7T;

  /// No description provided for @pg7B.
  ///
  /// In en, this message translates to:
  /// **'A week done! See how much you\'ve saved and choose what to spend it on.'**
  String get pg7B;

  /// No description provided for @pg8T.
  ///
  /// In en, this message translates to:
  /// **'Coffee, differently'**
  String get pg8T;

  /// No description provided for @pg8B.
  ///
  /// In en, this message translates to:
  /// **'If coffee is a trigger, change the place, the mug or the time. Make coffee a different ritual.'**
  String get pg8B;

  /// No description provided for @pg9T.
  ///
  /// In en, this message translates to:
  /// **'Sleep'**
  String get pg9T;

  /// No description provided for @pg9B.
  ///
  /// In en, this message translates to:
  /// **'Quitting can disturb sleep. Go to bed at the same time and skip coffee after 3 pm.'**
  String get pg9B;

  /// No description provided for @pg10T.
  ///
  /// In en, this message translates to:
  /// **'Stress'**
  String get pg10T;

  /// No description provided for @pg10B.
  ///
  /// In en, this message translates to:
  /// **'A cigarette doesn\'t relieve stress, only nicotine withdrawal. When tense, try breathing instead.'**
  String get pg10B;

  /// No description provided for @pg11T.
  ///
  /// In en, this message translates to:
  /// **'Snacks'**
  String get pg11T;

  /// No description provided for @pg11B.
  ///
  /// In en, this message translates to:
  /// **'Your appetite may grow. Keep healthy snacks handy: nuts, carrots, apples.'**
  String get pg11B;

  /// No description provided for @pg12T.
  ///
  /// In en, this message translates to:
  /// **'Alcohol'**
  String get pg12T;

  /// No description provided for @pg12B.
  ///
  /// In en, this message translates to:
  /// **'In the first weeks alcohol greatly raises the risk of a slip. Plan how your next get-together will go.'**
  String get pg12B;

  /// No description provided for @pg13T.
  ///
  /// In en, this message translates to:
  /// **'Craving diary'**
  String get pg13T;

  /// No description provided for @pg13B.
  ///
  /// In en, this message translates to:
  /// **'Today, log every craving: what came before it and what helped.'**
  String get pg13B;

  /// No description provided for @pg14T.
  ///
  /// In en, this message translates to:
  /// **'Two weeks'**
  String get pg14T;

  /// No description provided for @pg14B.
  ///
  /// In en, this message translates to:
  /// **'Your circulation is improving. Take the stairs — notice a difference?'**
  String get pg14B;

  /// No description provided for @pg15T.
  ///
  /// In en, this message translates to:
  /// **'The trap thought'**
  String get pg15T;

  /// No description provided for @pg15B.
  ///
  /// In en, this message translates to:
  /// **'“Just one won\'t hurt” is the main trap. Write down in advance what you\'ll answer yourself.'**
  String get pg15B;

  /// No description provided for @pg16T.
  ///
  /// In en, this message translates to:
  /// **'A reward'**
  String get pg16T;

  /// No description provided for @pg16B.
  ///
  /// In en, this message translates to:
  /// **'Treat yourself to something with the money you\'ve saved.'**
  String get pg16B;

  /// No description provided for @pg17T.
  ///
  /// In en, this message translates to:
  /// **'Busy hands'**
  String get pg17T;

  /// No description provided for @pg17B.
  ///
  /// In en, this message translates to:
  /// **'Find something for your hands: a pen, a grip trainer, beads. Keep it where the pack used to be.'**
  String get pg17B;

  /// No description provided for @pg18T.
  ///
  /// In en, this message translates to:
  /// **'Taste and smell'**
  String get pg18T;

  /// No description provided for @pg18B.
  ///
  /// In en, this message translates to:
  /// **'Flavors are getting brighter. Try a new dish today.'**
  String get pg18B;

  /// No description provided for @pg19T.
  ///
  /// In en, this message translates to:
  /// **'A short no'**
  String get pg19T;

  /// No description provided for @pg19B.
  ///
  /// In en, this message translates to:
  /// **'Prepare a line for smoking friends: “Thanks, I don\'t smoke.” The shorter, the easier.'**
  String get pg19B;

  /// No description provided for @pg20T.
  ///
  /// In en, this message translates to:
  /// **'A slip isn\'t failure'**
  String get pg20T;

  /// No description provided for @pg20B.
  ///
  /// In en, this message translates to:
  /// **'If you slipped, look at what caused it and add an if–then plan for that situation.'**
  String get pg20B;

  /// No description provided for @pg21T.
  ///
  /// In en, this message translates to:
  /// **'Three weeks'**
  String get pg21T;

  /// No description provided for @pg21B.
  ///
  /// In en, this message translates to:
  /// **'The new habit is settling in. Think about what has changed since day one.'**
  String get pg21B;

  /// No description provided for @pg22T.
  ///
  /// In en, this message translates to:
  /// **'Breathing before bed'**
  String get pg22T;

  /// No description provided for @pg22B.
  ///
  /// In en, this message translates to:
  /// **'Try 4-7-8 before bed: in for 4 s, hold for 7 s, out for 8 s.'**
  String get pg22B;

  /// No description provided for @pg23T.
  ///
  /// In en, this message translates to:
  /// **'Share your story'**
  String get pg23T;

  /// No description provided for @pg23B.
  ///
  /// In en, this message translates to:
  /// **'Tell someone about your journey. It strengthens your own decision too.'**
  String get pg23B;

  /// No description provided for @pg24T.
  ///
  /// In en, this message translates to:
  /// **'Against boredom'**
  String get pg24T;

  /// No description provided for @pg24B.
  ///
  /// In en, this message translates to:
  /// **'Make a list of 5 things to do when you get bored.'**
  String get pg24B;

  /// No description provided for @pg25T.
  ///
  /// In en, this message translates to:
  /// **'A year ahead'**
  String get pg25T;

  /// No description provided for @pg25B.
  ///
  /// In en, this message translates to:
  /// **'Work out how much you\'ll save in a year and set a big goal.'**
  String get pg25B;

  /// No description provided for @pg26T.
  ///
  /// In en, this message translates to:
  /// **'A new morning'**
  String get pg26T;

  /// No description provided for @pg26B.
  ///
  /// In en, this message translates to:
  /// **'Design a smoke-free morning: a glass of water, a stretch, your favorite music.'**
  String get pg26B;

  /// No description provided for @pg27T.
  ///
  /// In en, this message translates to:
  /// **'Lungs are clearing'**
  String get pg27T;

  /// No description provided for @pg27B.
  ///
  /// In en, this message translates to:
  /// **'Coughing may increase as your lungs clear. Spend more time outdoors.'**
  String get pg27B;

  /// No description provided for @pg28T.
  ///
  /// In en, this message translates to:
  /// **'A message to the future'**
  String get pg28T;

  /// No description provided for @pg28B.
  ///
  /// In en, this message translates to:
  /// **'Record a voice message about who you\'ll be a year from now without cigarettes.'**
  String get pg28B;

  /// No description provided for @pg29T.
  ///
  /// In en, this message translates to:
  /// **'Risky days'**
  String get pg29T;

  /// No description provided for @pg29B.
  ///
  /// In en, this message translates to:
  /// **'Think about upcoming holidays and trips: what will help you not slip?'**
  String get pg29B;

  /// No description provided for @pg30T.
  ///
  /// In en, this message translates to:
  /// **'One month!'**
  String get pg30T;

  /// No description provided for @pg30B.
  ///
  /// In en, this message translates to:
  /// **'A month done, and it gets easier from here. Celebrate and keep going: the hardest part is behind you.'**
  String get pg30B;

  /// No description provided for @pgOpenDay.
  ///
  /// In en, this message translates to:
  /// **'Open this day'**
  String get pgOpenDay;

  /// No description provided for @wgSos.
  ///
  /// In en, this message translates to:
  /// **'I want to smoke'**
  String get wgSos;

  /// No description provided for @laTitle.
  ///
  /// In en, this message translates to:
  /// **'Craving eases in'**
  String get laTitle;

  /// No description provided for @pfCoach.
  ///
  /// In en, this message translates to:
  /// **'Unlimited AI coach'**
  String get pfCoach;

  /// No description provided for @coRow.
  ///
  /// In en, this message translates to:
  /// **'AI coach'**
  String get coRow;

  /// No description provided for @coRowSub.
  ///
  /// In en, this message translates to:
  /// **'Answers when a craving hits or things get hard'**
  String get coRowSub;

  /// No description provided for @coTitle.
  ///
  /// In en, this message translates to:
  /// **'AI coach'**
  String get coTitle;

  /// No description provided for @coHello.
  ///
  /// In en, this message translates to:
  /// **'What\'s going on right now?'**
  String get coHello;

  /// No description provided for @coHelloSub.
  ///
  /// In en, this message translates to:
  /// **'Pick a prompt or write in your own words.'**
  String get coHelloSub;

  /// No description provided for @coQuick1.
  ///
  /// In en, this message translates to:
  /// **'I want to smoke right now'**
  String get coQuick1;

  /// No description provided for @coQuick2.
  ///
  /// In en, this message translates to:
  /// **'I slipped'**
  String get coQuick2;

  /// No description provided for @coQuick3.
  ///
  /// In en, this message translates to:
  /// **'I\'m very stressed'**
  String get coQuick3;

  /// No description provided for @coQuick4.
  ///
  /// In en, this message translates to:
  /// **'I can\'t sleep'**
  String get coQuick4;

  /// No description provided for @coPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Write what\'s happening'**
  String get coPlaceholder;

  /// No description provided for @coSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get coSend;

  /// No description provided for @coThinking.
  ///
  /// In en, this message translates to:
  /// **'The coach is typing…'**
  String get coThinking;

  /// No description provided for @coNote.
  ///
  /// In en, this message translates to:
  /// **'Answers come from AI, not a doctor.'**
  String get coNote;

  /// No description provided for @coLeft.
  ///
  /// In en, this message translates to:
  /// **'Free today: {n}.'**
  String coLeft(int n);

  /// No description provided for @coConsentTitle.
  ///
  /// In en, this message translates to:
  /// **'Answer with AI?'**
  String get coConsentTitle;

  /// No description provided for @coConsentBody.
  ///
  /// In en, this message translates to:
  /// **'Your messages and a short summary (smoke-free days, slips, triggers, your reason; no name or contacts) go to the NoSmoke server and to Google Gemini to get a reply. Google may use them to improve its services, and Google staff may read them. Don\'t share names, addresses or anything you wouldn\'t want others to see.'**
  String get coConsentBody;

  /// No description provided for @coAllow.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get coAllow;

  /// No description provided for @coNotNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get coNotNow;

  /// No description provided for @coOffline.
  ///
  /// In en, this message translates to:
  /// **'The coach works through the NoSmoke server. Connect it in Settings.'**
  String get coOffline;

  /// No description provided for @coError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t answer. Try again or open SOS.'**
  String get coError;

  /// No description provided for @coSos.
  ///
  /// In en, this message translates to:
  /// **'Open SOS'**
  String get coSos;

  /// No description provided for @coCrisis.
  ///
  /// In en, this message translates to:
  /// **'I\'m so sorry it\'s this hard right now. This matters more than cigarettes. Please talk to someone close to you right now or call your country\'s emergency number. Help is available.'**
  String get coCrisis;

  /// No description provided for @setLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get setLanguage;

  /// Language option: follow the phone language
  ///
  /// In en, this message translates to:
  /// **'Same as device'**
  String get setLanguageSystem;
}

class _AppL10nDelegate extends LocalizationsDelegate<AppL10n> {
  const _AppL10nDelegate();

  @override
  Future<AppL10n> load(Locale locale) {
    return SynchronousFuture<AppL10n>(lookupAppL10n(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'kk', 'ru'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppL10nDelegate old) => false;
}

AppL10n lookupAppL10n(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppL10nEn();
    case 'kk':
      return AppL10nKk();
    case 'ru':
      return AppL10nRu();
  }

  throw FlutterError(
    'AppL10n.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
