import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nosmoke/core/ui/app_colors.dart';
import 'package:nosmoke/features/appearance/data/app_icon_service.dart';
import 'package:nosmoke/features/appearance/presentation/appearance_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/fakes.dart';

double _contrast(Color a, Color b) {
  final la = a.computeLuminance(), lb = b.computeLuminance();
  return (max(la, lb) + 0.05) / (min(la, lb) + 0.05);
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('every palette keeps text readable (WCAG AA 4.5:1)', () {
    for (final p in AppPalette.values) {
      for (final b in Brightness.values) {
        final c = p.colors(b);
        for (final ink in [c.ink, c.inkSecondary, c.inkTertiary]) {
          expect(
            _contrast(ink, c.bg),
            greaterThanOrEqualTo(4.5),
            reason: '${p.name} $b',
          );
        }
        // Красный и зелёный не зависят от темы.
        expect(
          c.accent,
          b == Brightness.dark ? AppColors.dark.accent : AppColors.light.accent,
        );
      }
    }
  });

  test('palette and icon persist; reset goes back to classic', () async {
    final icons = FakeAppIconService();
    final a = AppearanceController(icons);
    await a.load();
    await a.setPalette(AppPalette.sky);
    expect(await a.setIcon(AppIconChoice.ocean), isTrue);

    final again = AppearanceController(icons);
    await again.load();
    expect(again.palette, AppPalette.sky);
    expect(again.icon, AppIconChoice.ocean);

    await again.reset();
    expect(icons.changes.last, AppIconChoice.classic);
    final cleared = AppearanceController(icons);
    await cleared.load();
    expect(cleared.palette, AppPalette.paper);
  });

  test('a refused icon change is not saved', () async {
    final a = AppearanceController(FakeAppIconService(supported: false));
    expect(await a.setIcon(AppIconChoice.violet), isFalse);
    expect(a.icon, AppIconChoice.classic);
  });
}
