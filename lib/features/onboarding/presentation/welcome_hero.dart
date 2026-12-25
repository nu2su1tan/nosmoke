import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/ui/app_colors.dart';

/// Иллюстрация приветствия: росток в «дышащих» кольцах (отсылка к дыханию в
/// SOS), дым рассеивается, рядом значок «не курить».
///
/// Занимает всё предложенное место и рисуется по центру, поэтому на низких
/// экранах просто становится меньше или пропадает. Анимация конечная
/// (около 30 секунд), чтобы не держать экран в вечной перерисовке, и
/// отключается вместе с анимациями системы.
class WelcomeHero extends StatefulWidget {
  const WelcomeHero({super.key});

  @override
  State<WelcomeHero> createState() => _WelcomeHeroState();
}

class _WelcomeHeroState extends State<WelcomeHero>
    with TickerProviderStateMixin {
  static const _loopPeriod = Duration(seconds: 5);

  late final AnimationController _intro = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );
  late final AnimationController _loop = AnimationController(
    vsync: this,
    duration: _loopPeriod,
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _intro.value = 1;
    } else {
      _intro.forward();
      _loop.repeat(count: 6);
    }
  }

  @override
  void dispose() {
    _intro.dispose();
    _loop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<AppColors>() ?? AppColors.light;
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: CustomPaint(
          size: Size.infinite,
          painter: _HeroPainter(
            colors: c,
            intro: _intro,
            loop: _loop,
            dark: Theme.of(context).brightness == Brightness.dark,
          ),
        ),
      ),
    );
  }
}

class _HeroPainter extends CustomPainter {
  _HeroPainter({
    required this.colors,
    required this.intro,
    required this.loop,
    required this.dark,
  }) : super(repaint: Listenable.merge([intro, loop]));

  final AppColors colors;
  final Animation<double> intro;
  final Animation<double> loop;
  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    final s = math.min(math.min(size.width, size.height), 320.0);
    if (s < 110) return;
    final center = Offset(size.width / 2, size.height / 2);
    final green = colors.positive;

    final grow = Curves.easeOutCubic.transform(
      (intro.value / 0.8).clamp(0.0, 1.0),
    );
    final pop = Curves.elasticOut.transform(
      ((intro.value - 0.45) / 0.55).clamp(0.0, 1.0),
    );
    final t = loop.value;
    // 0 → 1 → 0: вдох и выдох.
    final breath = (1 - math.cos(2 * math.pi * t)) / 2;

    // Мягкое свечение.
    canvas.drawCircle(
      center,
      s * 0.5,
      Paint()
        ..shader = RadialGradient(
          colors: [
            green.withValues(alpha: dark ? 0.26 : 0.20),
            green.withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(center: center, radius: s * 0.5)),
    );

    // Кольца дыхания.
    for (var k = 0; k < 3; k++) {
      final base = s * (0.30 + 0.085 * k);
      final r = base * (1 + 0.05 * (k + 1) * breath) * (0.6 + 0.4 * grow);
      canvas.drawCircle(
        center,
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = green.withValues(alpha: (0.42 - 0.12 * k) * grow),
      );
    }

    // Дым: точки уходят от кольца наружу и тают.
    final smoke = Paint();
    for (var i = 0; i < 9; i++) {
      final phase = (t * 1.0 + i / 9) % 1.0;
      final angle = -math.pi / 2 + (i - 4) * 0.62 + math.sin(i * 1.7) * 0.2;
      final dist = s * (0.34 + 0.16 * phase);
      final wobble = math.sin(phase * math.pi * 2 + i) * s * 0.012;
      final p =
          center +
          Offset(math.cos(angle), math.sin(angle)) * dist +
          Offset(wobble, 0);
      final fade = math.sin(phase * math.pi);
      smoke.color = colors.inkTertiary.withValues(alpha: 0.55 * fade * grow);
      canvas.drawCircle(p, s * (0.008 + 0.012 * (1 - phase)), smoke);
    }

    // Диск и росток.
    final discR = s * 0.22 * (0.85 + 0.15 * grow);
    canvas.drawCircle(center, discR, Paint()..color = colors.ink);
    _sprout(canvas, center, s, grow, green);

    // Значок «не курить» на кольце.
    if (pop > 0) {
      final badgeAngle = -math.pi / 4;
      final bc =
          center +
          Offset(math.cos(badgeAngle), math.sin(badgeAngle)) * s * 0.40;
      _noSmoking(canvas, bc, s * 0.085 * pop);
    }
  }

  void _sprout(Canvas canvas, Offset c, double s, double g, Color green) {
    if (g <= 0) return;
    final base = c + Offset(0, s * 0.085);
    final top = base + Offset(0, -s * 0.15 * g);
    final stem = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = s * 0.017
      ..color = green;
    final path = Path()
      ..moveTo(base.dx, base.dy)
      ..quadraticBezierTo(
        base.dx - s * 0.012,
        (base.dy + top.dy) / 2,
        top.dx,
        top.dy,
      );
    canvas.drawPath(path, stem);

    final leafLen = s * 0.115 * g;
    for (final side in [-1.0, 1.0]) {
      canvas.save();
      canvas.translate(top.dx, top.dy + s * 0.012);
      canvas.rotate(side * 0.95);
      final leaf = Path()
        ..moveTo(0, 0)
        ..quadraticBezierTo(leafLen * 0.25, -leafLen * 0.42, 0, -leafLen)
        ..quadraticBezierTo(-leafLen * 0.25, -leafLen * 0.42, 0, 0);
      canvas.drawPath(
        leaf,
        Paint()..color = side < 0 ? green : green.withValues(alpha: 0.78),
      );
      canvas.restore();
    }
  }

  void _noSmoking(Canvas canvas, Offset c, double r) {
    if (r < 2) return;
    // Подложка с тенью.
    canvas.drawCircle(
      c + Offset(0, r * 0.12),
      r,
      Paint()
        ..color = Colors.black.withValues(alpha: 0.10)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * 0.25),
    );
    canvas.drawCircle(c, r, Paint()..color = colors.bg);

    // Сигарета.
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(-math.pi / 4);
    final w = r * 1.15;
    final h = r * 0.26;
    final body = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset.zero, width: w, height: h),
      Radius.circular(h / 2),
    );
    canvas.drawRRect(body, Paint()..color = colors.ink);
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        Rect.fromLTWH(w * 0.16, -h / 2, w * 0.34, h),
        topRight: Radius.circular(h / 2),
        bottomRight: Radius.circular(h / 2),
      ),
      Paint()..color = const Color(0xFFD6A332),
    );
    canvas.drawCircle(
      Offset(-w / 2 + h * 0.2, 0),
      h * 0.42,
      Paint()..color = colors.accent,
    );
    canvas.restore();

    // Красное кольцо и перечёркивание.
    final red = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = r * 0.17
      ..color = colors.accent;
    canvas.drawCircle(c, r * 0.9, red);
    final d = r * 0.9 * math.sqrt1_2;
    canvas.drawLine(c + Offset(-d, -d), c + Offset(d, d), red);
  }

  @override
  bool shouldRepaint(_HeroPainter old) =>
      old.colors != colors || old.dark != dark;
}
