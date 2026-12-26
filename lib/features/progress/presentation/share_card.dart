import 'dart:ui' as ui;

import 'package:flutter/cupertino.dart';
import 'package:flutter/rendering.dart';

import '../../../core/services/analytics_service.dart';
import '../../../core/services/share_service.dart';
import '../../../core/ui/app_button.dart';
import '../../../core/ui/app_overlays.dart';
import '../../../l10n/tr.dart';
import '../../../app/session.dart';
import '../../profile/domain/profile.dart';
import '../domain/progress.dart';

/// Карточка прогресса: картинка, которой удобно делиться в сторис.
/// Цвета заданы жёстко, чтобы снимок выглядел одинаково в любой теме.
class ShareCard extends StatelessWidget {
  const ShareCard({super.key, required this.profile, required this.snap});

  final Profile profile;
  final ProgressSnapshot snap;

  static const _ink = Color(0xFF111111);
  static const _paper = Color(0xFFF6F3EC);
  static const _accent = Color(0xFF1F8A4C);

  @override
  Widget build(BuildContext context) {
    final days = snap.cleanDays;
    return Container(
      width: 320,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: _paper,
        borderRadius: BorderRadius.circular(24),
      ),
      child: DefaultTextStyle(
        style: const TextStyle(
          color: _ink,
          fontSize: 16,
          decoration: TextDecoration.none,
          fontWeight: FontWeight.w500,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'NOSMOKE',
              style: TextStyle(
                letterSpacing: 3,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 28),
            Text(
              '$days',
              key: const Key('share-days'),
              style: const TextStyle(
                fontSize: 112,
                height: 1,
                fontWeight: FontWeight.w800,
                letterSpacing: -4,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${tr.daysUnit(days)} · ${tr.progSmokeFree.toLowerCase()}',
              style: const TextStyle(
                fontSize: 20,
                color: _accent,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 28),
            Container(height: 1, color: const Color(0x33000000)),
            const SizedBox(height: 18),
            _Line(tr.statSaved, profile.money(snap.moneySaved)),
            const SizedBox(height: 10),
            _Line(tr.statAvoided, '${snap.cigsAvoided}'),
          ],
        ),
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Flexible(child: Text(label, style: const TextStyle(fontSize: 15))),
      const SizedBox(width: 12),
      Text(
        value,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
      ),
    ],
  );
}

/// Показывает карточку и кнопку «Поделиться». Снимок делается из того же
/// виджета, который видит пользователь.
Future<void> showShareCard(BuildContext context, Session session) {
  final snap = session.progressNow();
  return showImageShareSheet(
    context,
    title: tr.shCardTitle,
    card: ShareCard(profile: session.profile, snap: snap),
    sharer: session.services.sharer,
    caption: tr.shCardCaption,
    onShare: () => session.services.analytics.log(Ev.shareCard),
  );
}

/// Лист с превью картинки и кнопкой «Поделиться»: отправляется PNG ровно
/// того, что человек видит, с короткой подписью для чатов.
Future<void> showImageShareSheet(
  BuildContext context, {
  required String title,
  required Widget card,
  required ShareService sharer,
  String caption = '',
  VoidCallback? onShare,
}) => showAppSheet<void>(
  context,
  builder: (_) => _ImageShareSheet(
    title: title,
    card: card,
    sharer: sharer,
    caption: caption,
    onShare: onShare,
  ),
);

class _ImageShareSheet extends StatefulWidget {
  const _ImageShareSheet({
    required this.title,
    required this.card,
    required this.sharer,
    required this.caption,
    this.onShare,
  });

  final String title;
  final Widget card;
  final ShareService sharer;
  final String caption;
  final VoidCallback? onShare;

  @override
  State<_ImageShareSheet> createState() => _ImageShareSheetState();
}

class _ImageShareSheetState extends State<_ImageShareSheet> {
  final _boundary = GlobalKey();
  bool _busy = false;

  Future<void> _share() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final b =
          _boundary.currentContext!.findRenderObject()!
              as RenderRepaintBoundary;
      widget.onShare?.call();
      final image = await b.toImage(pixelRatio: 3);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      if (data == null) return;
      await widget.sharer.shareImage(
        data.buffer.asUint8List(),
        text: widget.caption,
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SheetTitle(widget.title),
        const SizedBox(height: 12),
        // Карточка фиксированной ширины; на узком экране уменьшается целиком.
        FittedBox(
          fit: BoxFit.scaleDown,
          // Картинка для чата не должна зависеть от размера шрифта системы:
          // она строится по макету и масштабируется целиком.
          child: MediaQuery.withNoTextScaling(
            child: RepaintBoundary(key: _boundary, child: widget.card),
          ),
        ),
        const SizedBox(height: 20),
        AppButton(
          key: const Key('share-card-send'),
          label: tr.shCardSend,
          icon: CupertinoIcons.share,
          onPressed: _busy ? null : _share,
        ),
      ],
    ),
  );
}
