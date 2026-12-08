import 'package:flutter/widgets.dart';

import '../../../app/links.dart';
import '../../../l10n/tr.dart';

/// Карточка для близкого: сколько стоят сигареты и где скачать NoSmoke.
/// Цвета заданы жёстко, чтобы картинка выглядела одинаково в любой теме.
class HelperShareCard extends StatelessWidget {
  const HelperShareCard({
    super.key,
    required this.perYear,
    required this.perTenYears,
  });

  final String perYear;
  final String perTenYears;

  static const _ink = Color(0xFF111111);
  static const _soft = Color(0xFF6B655E);
  static const _paper = Color(0xFFF6F3EC);
  static const _accent = Color(0xFFE3112B);

  @override
  Widget build(BuildContext context) {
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
            const SizedBox(height: 24),
            Text(tr.helperCardCosts, style: const TextStyle(color: _soft)),
            const SizedBox(height: 6),
            Text(
              perYear,
              key: const Key('helper-card-year'),
              style: const TextStyle(
                fontSize: 44,
                height: 1.05,
                fontWeight: FontWeight.w800,
                letterSpacing: -1.5,
                color: _accent,
              ),
            ),
            Text(
              tr.helperCardPerYear,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 16),
            Text(
              '$perTenYears ${tr.helperCardPerTenYears}',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 24),
            Container(height: 1, color: const Color(0x33000000)),
            const SizedBox(height: 18),
            Text(
              tr.helperCardCta,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text(
              tr.helperCardDownload,
              style: const TextStyle(fontSize: 14, color: _soft),
            ),
            const SizedBox(height: 4),
            const Text(
              appDownloadLabel,
              style: TextStyle(
                fontSize: 14,
                color: _ink,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
