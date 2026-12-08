import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../app/features.dart';
import '../../../app/session.dart';
import '../../../core/ui/app_colors.dart';
import '../../../core/ui/haptics.dart';
import '../../../l10n/app_localizations.dart';
import '../../achievements/data/achievements_store.dart';
import '../../achievements/domain/achievements.dart';
import '../../achievements/presentation/achievement_card.dart';
import '../../community/presentation/community_screen.dart';
import '../../diary/presentation/craving_analytics_screen.dart';
import '../../plans/presentation/plans_screen.dart';
import '../../settings/presentation/personal_section.dart';
import '../../appearance/presentation/appearance_controller.dart';
import '../../diary/presentation/diary_screen.dart';
import '../../health/presentation/health_screen.dart';
import '../../profile/domain/profile.dart';
import '../../progress/presentation/progress_screen.dart';
import '../../settings/presentation/settings_screen.dart';
import '../../sos/presentation/sos_screen.dart';

/// Нативная нижняя панель: Главная, Дневник, Здоровье, Награды (или
/// Сообщество, если включён сервер), Настройки.
class HomeShell extends StatefulWidget {
  const HomeShell({
    super.key,
    required this.session,
    required this.onReset,
    required this.onProfileChanged,
    this.appearance,
  });

  final Session session;

  /// Тема и иконка (живут дольше сессии).
  final AppearanceController? appearance;
  final Future<void> Function() onReset;
  final Future<void> Function(Profile profile) onProfileChanged;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;
  StreamSubscription<Uri?>? _widgetClicks;
  final _achievementsStore = AchievementsStore();
  Set<String>? _seen;
  bool _seenLoaded = false;
  bool _showingAchievement = false;
  Timer? _achievementTimer;
  AppLifecycleListener? _lifecycle;

  @override
  void didUpdateWidget(HomeShell old) {
    super.didUpdateWidget(old);
    // После смены плана сессия пересоздаётся, а экран остаётся тем же:
    // слушаем срывы уже в новой сессии.
    if (old.session != widget.session && _seenLoaded) {
      old.session.relapses.removeListener(_checkAchievements);
      old.session.smoked.removeListener(_checkAchievements);
      widget.session.relapses.addListener(_checkAchievements);
      widget.session.smoked.addListener(_checkAchievements);
    }
  }

  @override
  void initState() {
    super.initState();
    final w = widget.session.services.widgets;
    _widgetClicks = w.clicks.listen(_onWidgetUri);
    // Приложение могло быть запущено нажатием на виджет.
    w.launchUri().then(_onWidgetUri);
    // «Хочу курить» из Siri, «Команд» или Пункта управления.
    _lifecycle = AppLifecycleListener(onResume: _checkPendingSos);
    _checkPendingSos();
    _initAchievements();
  }

  Future<void> _checkPendingSos() async {
    final s = widget.session;
    if (!await s.services.system.consumePendingSos() || !mounted) return;
    setState(() => _index = 0);
    openSos(context, session: s);
  }

  Future<void> _initAchievements() async {
    _seen = await _achievementsStore.load();
    if (!mounted) return;
    _seenLoaded = true;
    final s = widget.session;
    s.relapses.addListener(_checkAchievements);
    s.smoked.addListener(_checkAchievements);
    // Серия растёт со временем, поэтому проверяем и по таймеру.
    _achievementTimer = Timer.periodic(const Duration(seconds: 20), (_) {
      _checkAchievements();
      // Челлендж «дней без срыва» тоже выполняется просто со временем.
      widget.session.challenges.evaluate();
    });
    _checkAchievements();
  }

  /// Показывает карточку для каждого нового достижения. При первом запуске
  /// уже полученные достижения молча отмечаются как виденные.
  Future<void> _checkAchievements() async {
    if (!_seenLoaded || _showingAchievement || !mounted) return;
    final all = computeAchievements(widget.session.progressNow());
    final first = _seen == null;
    final seen = _seen ?? <String>{};
    final fresh = newlyUnlocked(all, seen);
    if (fresh.isEmpty && !first) return;
    _seen = {...seen, ...fresh.map((a) => a.id)};
    await _achievementsStore.save(_seen!);
    if (first) return;
    _showingAchievement = true;
    try {
      for (final a in fresh) {
        if (!mounted) return;
        Haptics.success();
        await showAchievementPopup(context, a);
      }
    } finally {
      _showingAchievement = false;
    }
  }

  @override
  void dispose() {
    _widgetClicks?.cancel();
    _lifecycle?.dispose();
    _achievementTimer?.cancel();
    widget.session.relapses.removeListener(_checkAchievements);
    widget.session.smoked.removeListener(_checkAchievements);
    super.dispose();
  }

  /// nosmoke://sos из виджета открывает экран SOS.
  void _onWidgetUri(Uri? uri) {
    if (uri == null || !mounted) return;
    if (uri.host == 'sos') {
      setState(() => _index = 0);
      openSos(context, session: widget.session);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.session;
    final c = context.colors;
    final l = AppL10n.of(context);
    return Scaffold(
      backgroundColor: c.bg,
      body: IndexedStack(
        index: _index,
        children: [
          ProgressScreen(session: s),
          DiaryScreen(
            diary: s.diary,
            onOpenAnalytics: () => openCravingAnalytics(context, s),
            onOpenPlans: () => openPlans(context, s),
          ),
          HealthScreen(session: s),
          CommunityScreen(session: s),
          SettingsScreen(
            profile: s.profile,
            settings: s.settings,
            onReset: widget.onReset,
            onProfileChanged: widget.onProfileChanged,
            account: s.account,
            plan: s.plan,
            analytics: s.services.analytics,
            contacts: s.services.contacts,
            personal: ListenableBuilder(
              listenable: Listenable.merge([
                s.sosPrefs,
                s.plan,
                ?widget.appearance,
              ]),
              builder: (_, _) =>
                  PersonalSection(session: s, appearance: widget.appearance),
            ),
          ),
        ],
      ),
      // Панель вкладок имеет фиксированную высоту: подписи при крупном шрифте
      // системы ограничиваем, иначе они вылезают за пределы панели.
      bottomNavigationBar: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.15,
        child: CupertinoTabBar(
          currentIndex: _index,
          backgroundColor: c.bg.withValues(alpha: 0.92),
          activeColor: c.ink,
          inactiveColor: c.inkTertiary,
          border: Border(top: BorderSide(color: c.hairline, width: 0.5)),
          onTap: (i) {
            if (i != _index) Haptics.selection();
            setState(() => _index = i);
          },
          items: [
            BottomNavigationBarItem(
              icon: Icon(CupertinoIcons.house),
              activeIcon: Icon(CupertinoIcons.house_fill),
              label: l.tabHome,
            ),
            BottomNavigationBarItem(
              icon: Icon(CupertinoIcons.book),
              activeIcon: Icon(CupertinoIcons.book_fill),
              label: l.tabDiary,
            ),
            BottomNavigationBarItem(
              icon: Icon(CupertinoIcons.heart),
              activeIcon: Icon(CupertinoIcons.heart_fill),
              label: l.tabHealth,
            ),
            BottomNavigationBarItem(
              icon: Icon(
                communityEnabled
                    ? CupertinoIcons.person_2
                    : CupertinoIcons.rosette,
              ),
              activeIcon: Icon(
                communityEnabled
                    ? CupertinoIcons.person_2_fill
                    : CupertinoIcons.rosette,
              ),
              label: communityEnabled ? l.tabCommunity : l.tabChallenges,
            ),
            BottomNavigationBarItem(
              icon: Icon(CupertinoIcons.gear),
              activeIcon: Icon(CupertinoIcons.gear_solid),
              label: l.tabSettings,
            ),
          ],
        ),
      ),
    );
  }
}
