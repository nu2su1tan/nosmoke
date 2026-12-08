import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../app/session.dart';
import '../../../core/services/analytics_service.dart';
import '../../../core/services/phone_dialer.dart';
import '../../../core/ui/app_button.dart';
import '../../../core/ui/app_chip.dart';
import '../../../core/ui/app_colors.dart';
import '../../../core/ui/app_overlays.dart';
import '../../../core/ui/app_section.dart';
import '../../../core/ui/app_type.dart';
import '../../../core/ui/haptics.dart';
import '../../../core/ui/large_title_page.dart';
import '../../../core/utils/formatters.dart';
import '../../diary/domain/craving_entry.dart';
import '../../diary/presentation/diary_controller.dart';
import '../../health_data/data/health_source.dart';
import '../../plans/domain/coping_plan.dart';
import '../domain/breathing.dart';
import '../../voice/presentation/voice_controller.dart';
import '../../voice/presentation/voice_widgets.dart';
import '../../profile/domain/profile.dart';
import '../../relapse/presentation/relapse_sheet.dart';
import '../../settings/presentation/friend_dialog.dart';
import '../../settings/presentation/settings_controller.dart';
import '../../../l10n/tr.dart';

/// Длительность типичной тяги.
const cravingDuration = Duration(minutes: 5);

enum SosResult { overcame, relapsed }

List<String> get sosTips => [
  tr.sosTip1,
  tr.sosTip2,
  tr.sosTip3,
  tr.sosTip4,
  tr.sosTip5,
];

/// Короче этого дыхание в «Здоровье» не записываем: SOS открыли случайно.
const minMindful = Duration(seconds: 30);

/// Записывает время в SOS как «минуты осознанности», если человек включил
/// это в настройках SOS (только iPhone).
Future<void> logBreathing(Session s, DateTime from, DateTime to) async {
  if (!s.sosPrefs.logToHealth || !mindfulLoggingSupported) return;
  if (to.difference(from) < minMindful) return;
  await s.services.health.logMindful(from, to);
}

/// SOS уже на экране: второй запрос (виджет, Siri) не откроет его поверх.
Route<SosResult>? _sosRoute;

Future<void> openSos(BuildContext context, {required Session session}) async {
  if (_sosRoute?.isActive ?? false) return;
  session.services.analytics.log(Ev.sosOpened);
  final openedAt = DateTime.now();
  final route = _sosRoute = CupertinoPageRoute<SosResult>(
    fullscreenDialog: true,
    builder: (_) => SosScreen(session: session),
  );
  final result = await Navigator.of(context).push(route);
  if (result != null) {
    session.services.analytics.log(Ev.sosResult, {'result': result.name});
  }
  await logBreathing(session, openedAt, DateTime.now());
  if (result == SosResult.relapsed && context.mounted) {
    await showRelapseSheet(
      context,
      profile: session.profile,
      relapses: session.relapses,
      smoked: session.smoked.items,
    );
  }
}

class SosScreen extends StatefulWidget {
  const SosScreen({super.key, required this.session});

  final Session session;

  Profile get profile => session.profile;
  DiaryController get diary => session.diary;
  SettingsController get settings => session.settings;
  PhoneDialer get dialer => session.services.dialer;

  @override
  State<SosScreen> createState() => _SosScreenState();
}

class _SosScreenState extends State<SosScreen>
    with SingleTickerProviderStateMixin {
  /// Техника из настроек SOS (по умолчанию вдох 4 с, выдох 6 с).
  late final BreathingTechnique _tech = widget.session.sosPrefs.technique;
  late final AnimationController _breath = AnimationController(
    vsync: this,
    duration: Duration(seconds: _tech.cycle),
  )..repeat();
  BreathPhase _lastPhase = BreathPhase.inhale;
  Timer? _timer;
  Duration _left = cravingDuration;

  @override
  void initState() {
    super.initState();
    // Близкие увидят, что человеку сейчас тяжело (если сервер подключён).
    widget.session.supporters.pingSos();
    // Отсчёт виден на экране блокировки, если человек свернёт приложение.
    widget.session.services.system.sosStarted(
      title: tr.laTitle,
      reason: widget.profile.motivationText,
      left: _left,
    );
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_left <= Duration.zero) return;
      setState(() => _left -= const Duration(seconds: 1));
    });
    // Лёгкая вибрация на смене фазы: дышать можно с закрытыми глазами.
    _breath.addListener(() {
      final phase = _phase;
      if (phase != _lastPhase) {
        _lastPhase = phase;
        Haptics.light();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _breath.dispose();
    widget.session.services.system.sosEnded();
    final voice = widget.session.voice;
    if (voice.state == VoiceState.playing) voice.stopPlaying();
    super.dispose();
  }

  BreathPhase get _phase => _tech.at(_breath.value).$1;

  /// 0..1: размер круга в текущей фазе.
  double get _breathScale =>
      Curves.easeInOut.transform(_tech.scaleAt(_breath.value));

  /// Планы «если — то»: первым — для главного триггера из дневника.
  List<CopingPlan> get _plans {
    final top = widget.diary.insights.topTrigger;
    final all = widget.session.plans.plans;
    return [
      ...all.where((p) => p.trigger == top),
      ...all.where((p) => p.trigger != top),
    ].take(3).toList();
  }

  /// Свои советы первыми, потом стандартные.
  List<String> get _tips => [...widget.session.sosPrefs.tips, ...sosTips];

  String get _motivation {
    final p = widget.profile;
    if (p.motivationText.isNotEmpty) return p.motivationText;
    if (p.motivations.isNotEmpty) {
      return p.motivations.map((m) => m.label).join(', ');
    }
    return tr.sosFallbackWhy;
  }

  Future<void> _callFriend() async {
    final messenger = ScaffoldMessenger.of(context);
    var friend = widget.settings.friend;
    if (friend == null) {
      friend = await showFriendDialog(
        context,
        contacts: widget.session.services.contacts,
      );
      if (friend == null) return;
      await widget.settings.setFriend(friend);
    }
    final ok = await widget.dialer.call(friend.phone);
    if (!ok) {
      messenger.showSnackBar(SnackBar(content: Text(tr.sosPhoneFail)));
    }
  }

  /// Тяга прошла: сначала короткий опрос (его можно пропустить), потом запись.
  Future<void> _overcame() async {
    // Берём до await и до pop: после закрытия экрана context уже недействителен.
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    Haptics.success();
    final log = await showAppSheet<_CravingLog>(
      context,
      builder: (_) => const _LogSheet(),
    );
    await widget.diary.add(
      CravingEntry(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        at: DateTime.now(),
        trigger: log?.trigger,
        overcame: true,
        helped: log?.helped ?? '',
      ),
    );
    if (!mounted) return;
    navigator.pop(SosResult.overcame);
    messenger.showSnackBar(SnackBar(content: Text(tr.sosOvercameSnack)));
  }

  @override
  Widget build(BuildContext context) {
    final t = context.type;
    final c = context.colors;
    final done = _left <= Duration.zero;
    final still = MediaQuery.of(context).disableAnimations;
    final time = '${two(_left.inMinutes)}:${two(_left.inSeconds % 60)}';
    return ModalPage(
      title: tr.sosTitle,
      child: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              children: [
                // Дыхание — главный элемент экрана.
                AnimatedBuilder(
                  animation: _breath,
                  builder: (context, _) {
                    final eased = still ? 0.5 : _breathScale;
                    final size = 120 + 120 * eased;
                    return Semantics(
                      liveRegion: true,
                      label: breathLabel(_phase),
                      child: SizedBox(
                        height: 260,
                        child: Center(
                          child: Container(
                            width: size,
                            height: size,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: c.positive.withValues(
                                alpha: 0.12 + 0.18 * eased,
                              ),
                              border: Border.all(color: c.positive, width: 2),
                            ),
                            child: Text(breathLabel(_phase), style: t.headline),
                          ),
                        ),
                      ),
                    );
                  },
                ),
                if (_tech != BreathingTechnique.calm)
                  Text(
                    '${_tech.title} · ${_tech.pattern}',
                    key: const Key('sos-technique'),
                    textAlign: TextAlign.center,
                    style: t.caption,
                  ),
                const SizedBox(height: 8),
                Text(
                  done ? tr.sosWeakened : tr.sosPassesIn(time),
                  key: const Key('sos-timer'),
                  textAlign: TextAlign.center,
                  style: t.bodyStrong.copyWith(
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  tr.sosLasts,
                  textAlign: TextAlign.center,
                  style: t.callout,
                ),
                const SizedBox(height: 20),
                ListenableBuilder(
                  listenable: widget.settings,
                  builder: (context, _) {
                    final f = widget.settings.friend;
                    return AppButton(
                      label: f == null
                          ? tr.sosCallFriend
                          : tr.sosCallName(f.displayName),
                      icon: CupertinoIcons.phone_fill,
                      style: AppButtonStyle.outlined,
                      onPressed: _callFriend,
                    );
                  },
                ),
                if (_plans.isNotEmpty)
                  AppSection(
                    key: const Key('sos-plans'),
                    padding: const EdgeInsets.only(top: 28),
                    header: tr.plSosHeader,
                    children: [
                      for (final p in _plans)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: Text(
                            tr.plIfThen(
                              p.trigger.label.toLowerCase(),
                              p.actionInline,
                            ),
                            style: t.bodyStrong,
                          ),
                        ),
                    ],
                  ),
                AppSection(
                  padding: const EdgeInsets.only(top: 28),
                  header: tr.yourReason,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      child: Text('«$_motivation»', style: t.headline),
                    ),
                    // Свой голос в момент тяги: работает и без подписки.
                    if (widget.session.voice.message != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: VoicePlayButton(voice: widget.session.voice),
                      ),
                  ],
                ),
                AppSection(
                  padding: const EdgeInsets.only(top: 12),
                  header: tr.sosDistract,
                  children: [
                    for (var i = 0; i < _tips.length; i++)
                      AppRow(
                        title: _tips[i],
                        leading: SizedBox(
                          width: 24,
                          child: Text(
                            two(i + 1),
                            style: t.label.copyWith(fontSize: 12),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          // Итог тяги всегда под рукой, без прокрутки.
          DecoratedBox(
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: c.hairline, width: 0.5)),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 4),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppButton(label: tr.sosOvercame, onPressed: _overcame),
                  AppButton(
                    label: tr.sosSmokedAnyway,
                    style: AppButtonStyle.text,
                    onPressed: () => Navigator.pop(context, SosResult.relapsed),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CravingLog {
  const _CravingLog(this.trigger, this.helped);

  final Trigger? trigger;
  final String helped;
}

/// Короткий опрос после тяги: что её вызвало и что помогло.
class _LogSheet extends StatefulWidget {
  const _LogSheet();

  @override
  State<_LogSheet> createState() => _LogSheetState();
}

class _LogSheetState extends State<_LogSheet> {
  Trigger? _trigger;
  String _helped = '';

  @override
  Widget build(BuildContext context) {
    final t = context.type;
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SheetTitle(tr.sosLogTitle, subtitle: tr.sosLogBody),
          const SizedBox(height: 12),
          Text(tr.sosWhatTriggered, style: t.label),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final trg in Trigger.values)
                AppChip(
                  label: trg.label,
                  selected: _trigger == trg,
                  onTap: () =>
                      setState(() => _trigger = _trigger == trg ? null : trg),
                ),
            ],
          ),
          const SizedBox(height: 20),
          Text(tr.sosWhatHelped, style: t.label),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final a in copingActions)
                AppChip(
                  label: copingLabel(a),
                  selected: _helped == a,
                  onTap: () => setState(() => _helped = _helped == a ? '' : a),
                ),
            ],
          ),
          const SizedBox(height: 24),
          AppButton(
            label: tr.save,
            onPressed: () =>
                Navigator.pop(context, _CravingLog(_trigger, _helped)),
          ),
          AppButton(
            label: tr.onbSkip,
            style: AppButtonStyle.text,
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }
}
