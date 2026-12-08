import 'package:flutter/cupertino.dart';

import '../../../app/session.dart';
import '../../../core/ui/app_button.dart';
import '../../../core/ui/app_chip.dart';
import '../../../core/ui/app_colors.dart';
import '../../../core/ui/app_overlays.dart';
import '../../../core/ui/app_text_field.dart';
import '../../../core/ui/app_type.dart';
import '../../../core/ui/large_title_page.dart';
import '../../../l10n/tr.dart';
import '../../plan/domain/entitlements.dart';
import '../../plan/presentation/paywall_screen.dart';
import '../../sos/presentation/sos_screen.dart';
import '../domain/coach.dart';
import 'coach_controller.dart';

Future<void> openCoach(BuildContext context, Session s) =>
    Navigator.of(context).push<void>(
      CupertinoPageRoute(
        fullscreenDialog: true,
        builder: (_) => CoachScreen(session: s),
      ),
    );

class CoachScreen extends StatefulWidget {
  const CoachScreen({super.key, required this.session});

  final Session session;

  @override
  State<CoachScreen> createState() => _CoachScreenState();
}

class _CoachScreenState extends State<CoachScreen> {
  late final CoachController _chat = widget.session.newCoachChat()..load();
  final _input = TextEditingController();
  final _scroll = ScrollController();
  bool _offline = false;

  @override
  void initState() {
    super.initState();
    _chat.addListener(_scrollDown);
  }

  @override
  void dispose() {
    _chat.removeListener(_scrollDown);
    _chat.dispose();
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _scrollDown() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.jumpTo(_scroll.position.maxScrollExtent);
      }
    });
  }

  Future<void> _send(String text) async {
    final s = widget.session;
    switch (await _chat.send(text)) {
      case CoachSend.sent:
        _input.clear();
      case CoachSend.offline:
        setState(() => _offline = true);
      case CoachSend.needsConsent:
        if (await _askConsent() && mounted) {
          await _chat.allow();
          await _send(text);
        }
      case CoachSend.limit:
        if (await requirePremium(context, s.plan, PremiumFeature.coach) &&
            mounted) {
          await _send(text);
        }
    }
  }

  Future<bool> _askConsent() async =>
      await showAppSheet<bool>(
        context,
        builder: (ctx) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SheetTitle(tr.coConsentTitle, subtitle: tr.coConsentBody),
            const SizedBox(height: 16),
            AppButton(
              key: const Key('coach-allow'),
              label: tr.coAllow,
              onPressed: () => Navigator.of(ctx).pop(true),
            ),
            const SizedBox(height: 8),
            AppButton(
              label: tr.coNotNow,
              style: AppButtonStyle.text,
              onPressed: () => Navigator.of(ctx).pop(false),
            ),
          ],
        ),
      ) ??
      false;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.type;
    return ModalPage(
      title: tr.coTitle,
      child: ListenableBuilder(
        listenable: _chat,
        builder: (context, _) {
          final left = _chat.freeLeft;
          return Column(
            children: [
              Expanded(
                child: ListView(
                  controller: _scroll,
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                  children: [
                    if (_chat.messages.isEmpty) ...[
                      Text(tr.coHello, style: t.title),
                      const SizedBox(height: 6),
                      Text(tr.coHelloSub, style: t.callout),
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final q in [
                            tr.coQuick1,
                            tr.coQuick2,
                            tr.coQuick3,
                            tr.coQuick4,
                          ])
                            AppChip(
                              label: q,
                              selected: false,
                              onTap: () => _send(q),
                            ),
                        ],
                      ),
                    ],
                    for (final m in _chat.messages) _Bubble(m),
                    if (_chat.sending)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(tr.coThinking, style: t.caption),
                      ),
                    if (_offline)
                      Padding(
                        key: const Key('coach-offline'),
                        padding: const EdgeInsets.only(top: 16),
                        child: Text(tr.coOffline, style: t.callout),
                      ),
                    if (_chat.messages.any((m) => m.error) || _offline)
                      Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: AppButton(
                          label: tr.coSos,
                          style: AppButtonStyle.outlined,
                          onPressed: () =>
                              openSos(context, session: widget.session),
                        ),
                      ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                decoration: BoxDecoration(
                  border: Border(top: BorderSide(color: c.hairline)),
                ),
                child: SafeArea(
                  top: false,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: AppTextField(
                              controller: _input,
                              fieldKey: const Key('coach-field'),
                              placeholder: tr.coPlaceholder,
                              maxLength: 1000,
                              textCapitalization: TextCapitalization.sentences,
                            ),
                          ),
                          const SizedBox(width: 8),
                          CupertinoButton(
                            key: const Key('coach-send'),
                            padding: EdgeInsets.zero,
                            minimumSize: const Size(44, 44),
                            onPressed: _chat.sending
                                ? null
                                : () => _send(_input.text),
                            child: Icon(
                              CupertinoIcons.arrow_up_circle_fill,
                              size: 34,
                              semanticLabel: tr.coSend,
                              color: c.ink,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        left == null
                            ? tr.coNote
                            : '${tr.coNote} ${tr.coLeft(left)}',
                        key: const Key('coach-note'),
                        style: t.caption,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble(this.m);

  final CoachMessage m;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final mine = m.role == CoachRole.user;
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(top: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        constraints: const BoxConstraints(maxWidth: 300),
        decoration: BoxDecoration(
          color: mine ? c.fill : c.bg,
          border: mine ? null : Border.all(color: c.hairline),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(m.text, style: context.type.body),
      ),
    );
  }
}
