import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../app/session.dart';
import '../../../core/ui/app_colors.dart';
import '../../../core/ui/haptics.dart';
import '../../../l10n/app_localizations.dart';
import '../../achievements/data/achievements_store.dart';
import '../../achievements/domain/achievements.dart';
import '../../achievements/presentation/achievement_card.dart';
import '../../achievements/presentation/rewards_screen.dart';
import '../../settings/domain/app_language.dart';
import '../../diary/presentation/diary_screen.dart';
import '../../health/presentation/health_screen.dart';
import '../../profile/domain/profile.dart';
import '../../progress/presentation/progress_screen.dart';
import '../../settings/presentation/settings_screen.dart';
import '../../sos/presentation/sos_screen.dart';

/// Нативная нижняя панель: Главная, Дневник, Здоровье, Награды, Настройки.
class HomeShell extends StatefulWidget {
  const HomeShell({
    super.key,
    required this.session,
    required this.onReset,
    required this.onProfileChanged,
    this.language = AppLanguage.system,
    required this.onLanguageChanged,
    this.initialIndex = 0,
    this.onIndexChanged,
  });

  final Session session;
  final AppLanguage language;
  final ValueChanged<AppLanguage> onLanguageChanged;
  final int initialIndex;
  final ValueChanged<int>? onIndexChanged;
  final Future<void> Function() onReset;
  final Future<void> Function(Profile profile) onProfileChanged;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  late int _index = widget.initialIndex;
  StreamSubscription<Uri?>? _widgetClicks;
  final _achievementsStore = AchievementsStore();
  Set<String>? _seen;
  bool _seenLoaded = false;
  bool _showingAchievement = false;
  Timer? _achievementTimer;

  @override
  void initState() {
    super.initState();
    final w = widget.session.services.widgets;
    _widgetClicks = w.clicks.listen(_onWidgetUri);
    // Приложение могло быть запущено нажатием на виджет.
    w.launchUri().then(_onWidgetUri);
    _initAchievements();
  }

  Future<void> _initAchievements() async {
    final seen = await _achievementsStore.load();
    if (!mounted) return;
    _seen = seen;
    _seenLoaded = true;
    final s = widget.session;
    s.relapses.addListener(_checkAchievements);
    s.smoked.addListener(_checkAchievements);
    // Серия растёт со временем, поэтому проверяем и по таймеру.
    _achievementTimer = Timer.periodic(
      const Duration(seconds: 20),
      (_) => _checkAchievements(),
    );
    _checkAchievements();
  }

  /// Показывает карточку для каждого нового достижения. При первом запуске
  /// уже полученные достижения молча отмечаются как виденные.
  Future<void> _checkAchievements() async {
    if (!_seenLoaded || _showingAchievement || !mounted) return;
    // Во время стирания данных списки пустеют: это не повод что-то отмечать.
    if (widget.session.isWiping) return;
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
      widget.onIndexChanged?.call(0);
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
          DiaryScreen(diary: s.diary),
          HealthScreen(session: s),
          RewardsScreen(session: s),
          SettingsScreen(
            profile: s.profile,
            settings: s.settings,
            onReset: widget.onReset,
            onProfileChanged: widget.onProfileChanged,
            language: widget.language,
            onLanguageChanged: widget.onLanguageChanged,
            analytics: s.services.analytics,
          ),
        ],
      ),
      // Панель вкладок имеет фиксированную высоту, а подписи в пятой части
      // ширины экрана: как в системных приложениях iOS, они не растут вместе
      // с шрифтом системы, а на узком экране (iPhone SE) чуть мельче.
      bottomNavigationBar: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.0,
        child: CupertinoTheme(
          data: CupertinoTheme.of(context).copyWith(
            textTheme: CupertinoTextThemeData(
              tabLabelTextStyle: TextStyle(
                fontSize: MediaQuery.sizeOf(context).width < 340 ? 9 : 10,
                letterSpacing: -0.2,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          child: CupertinoTabBar(
            currentIndex: _index,
            backgroundColor: c.bg.withValues(alpha: 0.92),
            activeColor: c.ink,
            inactiveColor: c.inkTertiary,
            border: Border(top: BorderSide(color: c.hairline, width: 0.5)),
            onTap: (i) {
              if (i != _index) Haptics.selection();
              setState(() => _index = i);
              widget.onIndexChanged?.call(i);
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
                icon: Icon(CupertinoIcons.rosette),
                activeIcon: Icon(CupertinoIcons.rosette),
                label: l.tabChallenges,
              ),
              BottomNavigationBarItem(
                icon: Icon(CupertinoIcons.gear),
                activeIcon: Icon(CupertinoIcons.gear_solid),
                label: l.tabSettings,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
