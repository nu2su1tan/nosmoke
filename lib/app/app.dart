import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../l10n/app_localizations.dart';
import '../l10n/tr.dart';
import '../core/ui/app_button.dart';
import '../core/ui/app_type.dart';
import '../features/home/presentation/home_shell.dart';
import '../features/notifications/data/notification_service.dart';
import '../features/onboarding/presentation/onboarding_screen.dart';
import '../features/profile/data/profile_store.dart';
import '../features/profile/domain/profile.dart';
import '../features/settings/data/language_store.dart';
import '../features/settings/domain/app_language.dart';
import 'session.dart';

class NoSmokeApp extends StatefulWidget {
  const NoSmokeApp({super.key, this.store, this.services});

  final ProfileStore? store;
  final Services? services;

  @override
  State<NoSmokeApp> createState() => _NoSmokeAppState();
}

class _NoSmokeAppState extends State<NoSmokeApp> {
  late final ProfileStore _store = widget.store ?? ProfileStore();
  late final Services _services =
      widget.services ?? Services(notifications: LocalNotificationService());
  final _languageStore = LanguageStore();
  AppLanguage _language = AppLanguage.system;
  Session? _session;
  // Вкладка переживает смену сессии (правка плана в настройках).
  int _tab = 0;
  bool _loading = true;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    try {
      final language = await _languageStore.load();
      final profile = await _store.load();
      final session = profile == null
          ? null
          : await Session.start(profile, _services);
      if (!mounted) return;
      setState(() {
        _language = language;
        _session = session;
        _loading = false;
        _failed = false;
      });
    } catch (e) {
      debugPrint('Startup failed: $e');
      if (!mounted) return;
      setState(() {
        _loading = false;
        _failed = true;
      });
    }
  }

  void _retry() {
    setState(() {
      _loading = true;
      _failed = false;
    });
    _bootstrap();
  }

  Future<void> _onboardingDone(Profile p, bool reminders) async {
    await _store.save(p);
    final session = await Session.start(p, _services);
    if (!mounted) {
      session.dispose();
      return;
    }
    setState(() => _session = session);
    // Разрешение просим здесь, когда человек только что сам составил план.
    if (reminders) {
      try {
        await session.settings.setNotificationsEnabled(true);
      } catch (e) {
        debugPrint('Reminders opt-in failed: $e');
      }
    }
  }

  Future<void> _changeLanguage(AppLanguage language) async {
    if (language == _language) return;
    setState(() => _language = language);
    await _languageStore.save(language);
    // Тексты напоминаний зашиты в расписание: пересобираем их уже на новом
    // языке, когда приложение его применит.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _session?.scheduler.refresh();
    });
  }

  /// Меняет план (валюту, цену, дату старта…): сохраняет профиль и
  /// пересоздаёт сессию с новым профилем.
  Future<void> _changeProfile(Profile updated) async {
    final old = _session;
    if (old == null) return;
    await _store.save(updated);
    final session = await Session.start(updated, _services);
    if (!mounted) {
      session.dispose();
      return;
    }
    setState(() => _session = session);
    _disposeLater(old);
  }

  Future<void> _reset() async {
    final old = _session;
    await old?.wipe();
    await _store.clear();
    if (!mounted) return;
    _tab = 0;
    setState(() => _session = null);
    if (old != null) _disposeLater(old);
  }

  /// Освобождаем контроллеры после перестройки дерева, чтобы виджеты успели
  /// от них отписаться.
  void _disposeLater(Session s) {
    WidgetsBinding.instance.addPostFrameCallback((_) => s.dispose());
  }

  @override
  void dispose() {
    _session?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final session = _session;
    return MaterialApp(
      onGenerateTitle: (c) => AppL10n.of(c).appTitle,
      debugShowCheckedModeBanner: false,
      locale: _language.locale,
      theme: buildAppTheme(Brightness.light),
      darkTheme: buildAppTheme(Brightness.dark),
      themeMode: ThemeMode.system,
      // Язык по умолчанию берём с устройства; если его нет в списке, будет
      // английский. В настройках его можно выбрать вручную.
      supportedLocales: AppL10n.supportedLocales,
      localizationsDelegates: AppL10n.localizationsDelegates,
      builder: (context, child) {
        // Строки для кода без BuildContext (домен, форматтеры).
        setCurrentL10n(AppL10n.of(context));
        return child!;
      },
      home: _loading
          ? const Scaffold(body: Center(child: CupertinoActivityIndicator()))
          : _failed
          ? _StartupError(onRetry: _retry)
          : session == null
          ? OnboardingScreen(
              onDone: _onboardingDone,
              sharer: _services.sharer,
              analytics: _services.analytics,
            )
          : HomeShell(
              // Новая сессия = новый State: иначе экран остался бы подписан
              // на контроллеры старой сессии.
              key: ObjectKey(session),
              session: session,
              initialIndex: _tab,
              onIndexChanged: (i) => _tab = i,
              onReset: _reset,
              onProfileChanged: _changeProfile,
              language: _language,
              onLanguageChanged: _changeLanguage,
            ),
    );
  }
}

class _StartupError extends StatelessWidget {
  const _StartupError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final t = context.type;
    final l = AppL10n.of(context);
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text(l.startupFailedTitle, style: t.title),
              const SizedBox(height: 12),
              Text(l.startupFailedBody, style: t.callout),
              const SizedBox(height: 32),
              AppButton(label: l.retry, onPressed: onRetry),
            ],
          ),
        ),
      ),
    );
  }
}
