import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../l10n/app_localizations.dart';
import '../l10n/tr.dart';
import '../core/ui/app_button.dart';
import '../core/ui/app_type.dart';
import '../features/account/presentation/account_controller.dart';
import '../features/appearance/presentation/appearance_controller.dart';
import '../features/home/presentation/home_shell.dart';
import '../features/notifications/data/notification_service.dart';
import '../features/onboarding/presentation/onboarding_screen.dart';
import '../features/profile/data/profile_store.dart';
import '../features/profile/domain/profile.dart';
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
  late final AppearanceController _appearance = AppearanceController(
    _services.appIcon,
  );
  Session? _session;
  bool _loading = true;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    try {
      await _appearance.load();
      final profile = await _store.load();
      if (profile == null) unawaited(_finishDeletions());
      final session = profile == null
          ? null
          : await Session.start(profile, _services);
      if (!mounted) return;
      setState(() {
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

  Future<void> _finishDeletions() async {
    final client = _services.httpClient();
    try {
      await AccountController.retryPendingDeletions(client);
    } catch (e) {
      debugPrint('Pending deletions failed: $e');
    } finally {
      client.close();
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
    if (!mounted) return;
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

  /// Меняет план (валюту, цену, дату старта…): сохраняет профиль и
  /// пересоздаёт сессию с новым профилем.
  Future<void> _changeProfile(Profile updated) async {
    final old = _session;
    if (old == null) return;
    await _store.save(updated);
    final session = await Session.start(updated, _services);
    if (!mounted) return;
    setState(() => _session = session);
    _disposeLater(old);
  }

  Future<void> _reset() async {
    final old = _session;
    await old?.wipe();
    await _appearance.reset();
    await _store.clear();
    if (!mounted) return;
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
    _appearance.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final session = _session;
    return ListenableBuilder(
      listenable: _appearance,
      builder: (context, _) => _app(session),
    );
  }

  Widget _app(Session? session) {
    return MaterialApp(
      onGenerateTitle: (c) => AppL10n.of(c).appTitle,
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(Brightness.light, _appearance.palette),
      darkTheme: buildAppTheme(Brightness.dark, _appearance.palette),
      themeMode: ThemeMode.system,
      // Язык из настроек приложения, иначе с устройства; если его нет в
      // списке, будет английский.
      locale: _appearance.locale,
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
              session: session,
              appearance: _appearance,
              onReset: _reset,
              onProfileChanged: _changeProfile,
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
