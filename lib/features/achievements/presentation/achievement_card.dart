import 'dart:math' as math;

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../core/ui/app_colors.dart';
import '../../../core/ui/app_progress_bar.dart';
import '../domain/achievements.dart';
import '../../../l10n/tr.dart';

enum _Rim { bronze, silver, gold }

/// Сцена в «террариуме»: растение растёт вместе с серией, лёгкие очищаются
/// вместе с числом не выкуренных сигарет.
enum _Scene {
  seed,
  sprout,
  shoot,
  bud,
  flower,
  tree,
  goldTree,
  lungs0,
  lungs1,
  lungs2,
}

_Scene _sceneFor(Achievement a) {
  if (a.kind == AchievementKind.cigarettes) {
    return switch (a.value) {
      100 => _Scene.lungs0,
      500 => _Scene.lungs1,
      _ => _Scene.lungs2,
    };
  }
  return switch (a.value) {
    1 => _Scene.seed,
    3 => _Scene.sprout,
    7 => _Scene.shoot,
    14 => _Scene.bud,
    30 => _Scene.flower,
    100 => _Scene.tree,
    _ => _Scene.goldTree,
  };
}

_Rim _rimFor(Achievement a) {
  if (a.kind == AchievementKind.cigarettes) {
    return switch (a.value) {
      100 => _Rim.bronze,
      500 => _Rim.silver,
      _ => _Rim.gold,
    };
  }
  return switch (a.value) {
    1 || 3 => _Rim.bronze,
    7 || 14 => _Rim.silver,
    _ => _Rim.gold,
  };
}

List<Color> _rimColors(_Rim r) => switch (r) {
  _Rim.bronze => const [Color(0xFFE6BC8E), Color(0xFFA9703F)],
  _Rim.silver => const [Color(0xFFEAEDF2), Color(0xFFA6B0BF)],
  _Rim.gold => const [Color(0xFFF7DE8F), Color(0xFFD6A332)],
};

String _pillText(Achievement a) => a.kind == AchievementKind.streak
    ? tr.achPillDays(a.value)
    : tr.achPillCigs(a.value);

String progressLabel(Achievement a) => a.kind == AchievementKind.streak
    ? tr.achProgDays(a.current, a.value)
    : tr.achProgCigs(a.current, a.value);

const _grayscale = ColorFilter.matrix(<double>[
  0.2126, 0.7152, 0.0722, 0, 0, //
  0.2126, 0.7152, 0.0722, 0, 0,
  0.2126, 0.7152, 0.0722, 0, 0,
  0, 0, 0, 1, 0,
]);

// ---------------------------------------------------------------------------
// Рисунок
// ---------------------------------------------------------------------------

class _TerrariumPainter extends CustomPainter {
  const _TerrariumPainter(this.scene, this.rim);

  final _Scene scene;
  final _Rim rim;

  static const _leafLight = Color(0xFF7DCB8F);
  static const _leafDark = Color(0xFF55AB6E);
  static const _stem = Color(0xFF4FA568);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 100, size.height / 100);
    final rc = _rimColors(rim);
    // рамка
    canvas.drawCircle(
      const Offset(50, 50),
      50,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: rc,
        ).createShader(const Rect.fromLTWH(0, 0, 100, 100)),
    );
    // стекло
    canvas.save();
    canvas.clipPath(
      Path()
        ..addOval(Rect.fromCircle(center: const Offset(50, 50), radius: 43)),
    );
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, 100, 100),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFD3E8FA), Color(0xFFFBF4E4)],
        ).createShader(const Rect.fromLTWH(0, 0, 100, 100)),
    );
    final lungs = scene.index >= _Scene.lungs0.index;
    if (!lungs) _soil(canvas);
    switch (scene) {
      case _Scene.seed:
        _seed(canvas);
      case _Scene.sprout:
        _plant(
          canvas,
          top: 48,
          leaves: [
            (const Offset(50, 51), const Offset(33, 41), true),
            (const Offset(50, 51), const Offset(67, 41), false),
          ],
        );
      case _Scene.shoot:
        _plant(
          canvas,
          top: 26,
          leaves: [
            (const Offset(50, 60), const Offset(29, 52), true),
            (const Offset(50, 50), const Offset(72, 42), false),
            (const Offset(50, 40), const Offset(34, 31), true),
          ],
        );
        canvas.drawCircle(
          const Offset(80, 25),
          9,
          Paint()..color = const Color(0xFFF7C95A),
        );
      case _Scene.bud:
        _plant(
          canvas,
          top: 34,
          leaves: [
            (const Offset(50, 59), const Offset(31, 52), true),
            (const Offset(50, 51), const Offset(69, 43), false),
          ],
        );
        canvas.drawOval(
          Rect.fromCenter(center: const Offset(50, 27), width: 12, height: 17),
          Paint()..color = const Color(0xFFF29AB0),
        );
        canvas.drawPath(
          Path()
            ..moveTo(42, 31)
            ..lineTo(58, 31)
            ..lineTo(50, 38)
            ..close(),
          Paint()..color = _stem,
        );
      case _Scene.flower:
        _plant(
          canvas,
          top: 36,
          leaves: [
            (const Offset(50, 60), const Offset(29, 51), true),
            (const Offset(50, 53), const Offset(71, 44), false),
          ],
        );
        for (var i = 0; i < 5; i++) {
          final a = -math.pi / 2 + i * 2 * math.pi / 5;
          canvas.drawCircle(
            Offset(50 + 8.5 * math.cos(a), 29 + 8.5 * math.sin(a)),
            7.5,
            Paint()..color = const Color(0xFFF29AB5),
          );
        }
        canvas.drawCircle(
          const Offset(50, 29),
          5.5,
          Paint()..color = const Color(0xFFF7CC4B),
        );
      case _Scene.tree:
        _tree(canvas, const Color(0xFF8FCB9B), const Color(0xFFE8707A));
      case _Scene.goldTree:
        _tree(canvas, const Color(0xFFF4C95D), const Color(0xFFE08A3C));
        _sparkle(canvas, const Offset(22, 30), 6);
        _sparkle(canvas, const Offset(78, 22), 5);
        _sparkle(canvas, const Offset(80, 50), 4);
      case _Scene.lungs0:
        _lungs(canvas, const Color(0xFFBFA3A0));
        _cloud(canvas, const Offset(28, 24), 1.1);
      case _Scene.lungs1:
        _lungs(canvas, const Color(0xFFD7A5A5));
        _cloud(canvas, const Offset(26, 24), 0.7);
        _leaf(canvas, const Offset(66, 26), const Offset(80, 20), 6, _leafDark);
      case _Scene.lungs2:
        _lungs(canvas, const Color(0xFFEFA0A8));
        _leaf(
          canvas,
          const Offset(34, 26),
          const Offset(20, 20),
          6,
          _leafLight,
        );
        _leaf(canvas, const Offset(66, 26), const Offset(80, 20), 6, _leafDark);
        _sparkle(canvas, const Offset(22, 50), 4);
        _sparkle(canvas, const Offset(78, 50), 4);
    }
    // блик на стекле
    canvas.drawCircle(
      const Offset(30, 28),
      26,
      Paint()
        ..shader =
            RadialGradient(
              colors: [
                Colors.white.withValues(alpha: 0.35),
                Colors.white.withValues(alpha: 0),
              ],
            ).createShader(
              Rect.fromCircle(center: const Offset(30, 28), radius: 26),
            ),
    );
    canvas.restore();
    canvas.restore();
  }

  void _soil(Canvas canvas) {
    canvas.drawPath(
      Path()
        ..moveTo(0, 74)
        ..quadraticBezierTo(50, 62, 100, 74)
        ..lineTo(100, 100)
        ..lineTo(0, 100)
        ..close(),
      Paint()..color = const Color(0xFF8A5F3D),
    );
    canvas.drawPath(
      Path()
        ..moveTo(0, 85)
        ..quadraticBezierTo(50, 75, 100, 85)
        ..lineTo(100, 100)
        ..lineTo(0, 100)
        ..close(),
      Paint()..color = const Color(0xFF6A4A2D),
    );
  }

  void _leaf(Canvas canvas, Offset base, Offset tip, double w, Color color) {
    final mid = Offset.lerp(base, tip, 0.5)!;
    final d = tip - base;
    final n = Offset(-d.dy, d.dx) / d.distance;
    canvas.drawPath(
      Path()
        ..moveTo(base.dx, base.dy)
        ..quadraticBezierTo(
          mid.dx + n.dx * w,
          mid.dy + n.dy * w,
          tip.dx,
          tip.dy,
        )
        ..quadraticBezierTo(
          mid.dx - n.dx * w,
          mid.dy - n.dy * w,
          base.dx,
          base.dy,
        ),
      Paint()..color = color,
    );
  }

  void _plant(
    Canvas canvas, {
    required double top,
    required List<(Offset, Offset, bool)> leaves,
  }) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(48.5, top, 51.5, 69),
        const Radius.circular(1.5),
      ),
      Paint()..color = _stem,
    );
    for (final l in leaves) {
      _leaf(canvas, l.$1, l.$2, 7, l.$3 ? _leafLight : _leafDark);
    }
  }

  void _seed(Canvas canvas) {
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(50, 69), width: 15, height: 9),
      Paint()..color = const Color(0xFFB9855A),
    );
    canvas.drawPath(
      Path()
        ..moveTo(45, 69)
        ..quadraticBezierTo(50, 66.5, 55, 69),
      Paint()
        ..color = const Color(0xFF8A5F3D)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
    // капля
    canvas.drawPath(
      Path()
        ..moveTo(50, 26)
        ..quadraticBezierTo(57, 36, 56, 40)
        ..arcToPoint(
          const Offset(44, 40),
          radius: const Radius.circular(6),
          clockwise: true,
        )
        ..quadraticBezierTo(43, 36, 50, 26),
      Paint()..color = const Color(0xFF7EC3F0),
    );
  }

  void _tree(Canvas canvas, Color crown, Color fruit) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTRB(46.5, 48, 53.5, 69),
        const Radius.circular(2),
      ),
      Paint()..color = const Color(0xFFA38A7A),
    );
    final p = Paint()..color = crown;
    canvas.drawCircle(const Offset(50, 33), 16, p);
    canvas.drawCircle(const Offset(37, 44), 12, p);
    canvas.drawCircle(const Offset(63, 44), 12, p);
    final f = Paint()..color = fruit;
    for (final o in const [
      Offset(43, 33),
      Offset(58, 28),
      Offset(63, 44),
      Offset(40, 47),
    ]) {
      canvas.drawCircle(o, 3, f);
    }
  }

  void _lungs(Canvas canvas, Color color) {
    final left = Path()
      ..moveTo(46, 38)
      ..cubicTo(30, 38, 22, 60, 25, 75)
      ..cubicTo(27, 82, 38, 82, 44, 76)
      ..cubicTo(47, 72, 47, 50, 46, 38)
      ..close();
    final right = Path()
      ..moveTo(54, 38)
      ..cubicTo(70, 38, 78, 60, 75, 75)
      ..cubicTo(73, 82, 62, 82, 56, 76)
      ..cubicTo(53, 72, 53, 50, 54, 38)
      ..close();
    final p = Paint()..color = color;
    canvas.drawPath(left, p);
    canvas.drawPath(right, p);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTRB(48.5, 24, 51.5, 44),
        const Radius.circular(1.5),
      ),
      Paint()..color = Color.lerp(color, Colors.white, 0.35)!,
    );
    final line = Paint()
      ..color = Colors.white.withValues(alpha: 0.6)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 1.8;
    canvas.drawPath(
      Path()
        ..moveTo(50, 44)
        ..quadraticBezierTo(44, 50, 38, 62)
        ..moveTo(50, 44)
        ..quadraticBezierTo(56, 50, 62, 62),
      line,
    );
  }

  void _cloud(Canvas canvas, Offset c, double k) {
    final p = Paint()..color = const Color(0xFF9B9BA2);
    canvas.drawCircle(c, 6 * k, p);
    canvas.drawCircle(c + Offset(7 * k, 1 * k), 5 * k, p);
    canvas.drawCircle(c + Offset(-6 * k, 2 * k), 4.5 * k, p);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: c + Offset(1 * k, 5 * k),
          width: 20 * k,
          height: 6 * k,
        ),
        Radius.circular(3 * k),
      ),
      p,
    );
  }

  void _sparkle(Canvas canvas, Offset c, double r) {
    canvas.drawPath(
      Path()
        ..moveTo(c.dx, c.dy - r)
        ..quadraticBezierTo(c.dx, c.dy, c.dx + r, c.dy)
        ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy + r)
        ..quadraticBezierTo(c.dx, c.dy, c.dx - r, c.dy)
        ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy - r),
      Paint()..color = Colors.white.withValues(alpha: 0.9),
    );
  }

  @override
  bool shouldRepaint(_TerrariumPainter old) =>
      old.scene != scene || old.rim != rim;
}

// ---------------------------------------------------------------------------
// Виджеты
// ---------------------------------------------------------------------------

/// Круглая эмблема с плашкой («7 ДНЕЙ») поверх нижнего края.
class AchievementEmblem extends StatelessWidget {
  const AchievementEmblem({super.key, required this.a, this.size = 110});

  final Achievement a;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final locked = !a.unlocked;
    final pillH = size * 0.26;
    Widget art = CustomPaint(
      size: Size.square(size),
      painter: _TerrariumPainter(_sceneFor(a), _rimFor(a)),
    );
    if (locked) {
      art = Opacity(
        opacity: 0.45,
        child: ColorFiltered(colorFilter: _grayscale, child: art),
      );
    }
    final pillColor = locked ? c.hairline : const Color(0xFF26231F);
    final pillFg = locked ? c.inkSecondary : Colors.white;
    return SizedBox(
      width: size,
      height: size + pillH / 2,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.topCenter,
        children: [
          art,
          Positioned(
            bottom: 0,
            child: Container(
              height: pillH,
              padding: EdgeInsets.symmetric(horizontal: size * 0.14),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: pillColor,
                borderRadius: BorderRadius.circular(pillH),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (locked) ...[
                    Icon(
                      CupertinoIcons.lock_fill,
                      size: pillH * 0.45,
                      color: pillFg,
                    ),
                    SizedBox(width: size * 0.04),
                  ],
                  Text(
                    _pillText(a),
                    style: TextStyle(
                      color: pillFg,
                      fontSize: pillH * 0.48,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.4,
                      decoration: TextDecoration.none,
                    ),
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

/// Карточка для сетки на вкладке «Достижения». [showProgress] рисует полоску
/// прогресса у ближайшего ещё не полученного достижения.
class AchievementCard extends StatelessWidget {
  const AchievementCard({
    super.key,
    required this.a,
    this.showProgress = false,
  });

  final Achievement a;
  final bool showProgress;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final bg = a.unlocked
        ? (dark ? c.fill : const Color(0xFFFFFDF9))
        : (dark ? c.bg : c.fill);
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 16, 12, 16),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: c.hairline),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AchievementEmblem(a: a, size: 104),
          const SizedBox(height: 14),
          Text(
            a.title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.3,
              color: c.ink,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            showProgress && !a.unlocked ? progressLabel(a) : a.description,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: c.inkSecondary,
            ),
          ),
          if (showProgress && !a.unlocked) ...[
            const SizedBox(height: 10),
            AppProgressBar(
              value: (a.current / a.value).clamp(0.0, 1.0),
              color: c.positive,
            ),
          ],
        ],
      ),
    );
  }
}

/// Всплывающая карточка при получении достижения.
Future<void> showAchievementPopup(BuildContext context, Achievement a) {
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: tr.close,
    barrierColor: const Color(0xB3000000),
    transitionDuration: const Duration(milliseconds: 450),
    pageBuilder: (ctx, _, _) => _Popup(a: a),
    transitionBuilder: (ctx, anim, _, child) {
      final curved = CurvedAnimation(parent: anim, curve: Curves.elasticOut);
      return FadeTransition(
        opacity: CurvedAnimation(parent: anim, curve: Curves.easeOut),
        child: ScaleTransition(scale: curved, child: child),
      );
    },
  );
}

class _Popup extends StatelessWidget {
  const _Popup({required this.a});

  final Achievement a;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Center(
      child: Material(
        color: Colors.transparent,
        child: Container(
          key: const Key('achievement-popup'),
          margin: const EdgeInsets.symmetric(horizontal: 32),
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 20),
          decoration: BoxDecoration(
            color: dark ? c.fill : const Color(0xFFFFFDF9),
            borderRadius: BorderRadius.circular(36),
            border: Border.all(color: c.hairline),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                tr.achNew,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.5,
                  color: c.inkSecondary,
                ),
              ),
              const SizedBox(height: 24),
              AchievementEmblem(a: a, size: 190),
              const SizedBox(height: 24),
              Text(
                a.title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.6,
                  color: c.ink,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                a.description,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: c.inkSecondary,
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: CupertinoButton.filled(
                  borderRadius: BorderRadius.circular(16),
                  color: c.ink,
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(tr.achGreat, style: TextStyle(color: c.bg)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
