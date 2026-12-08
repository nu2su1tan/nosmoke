import 'package:flutter/cupertino.dart';

import '../../../app/session.dart';
import '../../../core/ui/app_button.dart';
import '../../../core/ui/app_colors.dart';
import '../../../core/ui/app_overlays.dart';
import '../../../core/ui/app_type.dart';
import '../../../core/utils/formatters.dart';
import '../../../l10n/tr.dart';
import '../../plan/domain/entitlements.dart';
import '../../plan/presentation/paywall_screen.dart';
import 'voice_controller.dart';

String formatClock(int seconds) => '${seconds ~/ 60}:${two(seconds % 60)}';

/// Лист «Послание себе». Записывать — NoSmoke+; если послание уже есть,
/// лист открывается и без подписки (послушать или удалить).
Future<void> openVoiceSheet(BuildContext context, Session session) async {
  if (session.voice.message == null &&
      !await requirePremium(
        context,
        session.plan,
        PremiumFeature.voiceMessage,
      )) {
    return;
  }
  if (!context.mounted) return;
  await showAppSheet<void>(
    context,
    builder: (_) => _VoiceSheet(session: session),
  );
  // Ушли с листа во время записи или прослушивания — останавливаем.
  final v = session.voice;
  if (v.state == VoiceState.recording) await v.stopRecording();
  if (v.state == VoiceState.playing) await v.stopPlaying();
}

class _VoiceSheet extends StatefulWidget {
  const _VoiceSheet({required this.session});

  final Session session;

  @override
  State<_VoiceSheet> createState() => _VoiceSheetState();
}

class _VoiceSheetState extends State<_VoiceSheet> {
  bool _noMic = false;

  VoiceController get _v => widget.session.voice;

  Future<void> _record() async {
    final ok = await _v.startRecording();
    if (mounted) setState(() => _noMic = !ok);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.type;
    final c = context.colors;
    final canRecord = widget.session.plan.can(PremiumFeature.voiceMessage);
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
      child: ListenableBuilder(
        listenable: _v,
        builder: (context, _) {
          final m = _v.message;
          final recording = _v.state == VoiceState.recording;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              SheetTitle(tr.vcTitle),
              const SizedBox(height: 4),
              Text(tr.vcIntro, style: t.callout),
              const SizedBox(height: 20),
              if (recording) ...[
                Row(
                  children: [
                    Icon(CupertinoIcons.circle_fill, color: c.accent, size: 14),
                    const SizedBox(width: 8),
                    Text(
                      tr.vcRecording(formatClock(_v.elapsed)),
                      key: const Key('voice-recording'),
                      style: t.bodyStrong,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(tr.vcMax(VoiceController.maxSeconds), style: t.caption),
                const SizedBox(height: 16),
                AppButton(
                  key: const Key('voice-stop-rec'),
                  label: tr.vcStopRec,
                  icon: CupertinoIcons.stop_fill,
                  onPressed: _v.stopRecording,
                ),
              ] else ...[
                if (m != null) ...[
                  VoicePlayButton(voice: _v),
                  const SizedBox(height: 6),
                  Text(
                    tr.vcRecordedOn(formatDayMonth(m.recordedAt)),
                    style: t.caption,
                  ),
                  const SizedBox(height: 16),
                ],
                if (_noMic) ...[
                  Text(
                    tr.vcNoMic,
                    key: const Key('voice-no-mic'),
                    style: t.callout.copyWith(color: c.accent),
                  ),
                  const SizedBox(height: 12),
                ],
                if (canRecord)
                  AppButton(
                    key: const Key('voice-record'),
                    label: m == null ? tr.vcRecord : tr.vcRerecord,
                    icon: CupertinoIcons.mic_fill,
                    style: m == null
                        ? AppButtonStyle.filled
                        : AppButtonStyle.outlined,
                    onPressed: _record,
                  ),
                if (m != null)
                  AppButton(
                    key: const Key('voice-delete'),
                    label: tr.vcDelete,
                    style: AppButtonStyle.text,
                    onPressed: () async {
                      await _v.clear();
                      if (context.mounted) Navigator.pop(context);
                    },
                  ),
              ],
            ],
          );
        },
      ),
    );
  }
}

/// «Послушать себя · 0:42» / «Остановить». Работает и без подписки.
class VoicePlayButton extends StatelessWidget {
  const VoicePlayButton({super.key, required this.voice});

  final VoiceController voice;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: voice,
    builder: (context, _) {
      final m = voice.message;
      if (m == null) return const SizedBox.shrink();
      final playing = voice.state == VoiceState.playing;
      return AppButton(
        key: const Key('voice-play'),
        label: playing ? tr.vcStopPlay : tr.vcListen(formatClock(m.seconds)),
        icon: playing ? CupertinoIcons.stop_fill : CupertinoIcons.play_fill,
        style: AppButtonStyle.outlined,
        onPressed: playing ? voice.stopPlaying : voice.play,
      );
    },
  );
}
