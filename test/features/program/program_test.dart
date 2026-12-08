import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:nosmoke/features/program/domain/program.dart';
import 'package:nosmoke/features/program/presentation/program_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/fakes.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('program day counts from the quit date', () {
    final p = makeProfile(quitDate: DateTime(2026, 12, 1));
    expect(programDay(p, DateTime(2026, 11, 30, 23)), 0);
    expect(programDay(p, DateTime(2026, 12, 1, 8)), 1);
    expect(programDay(p, DateTime(2026, 12, 30)), 30);
  });

  test('first days are free; later days need NoSmoke+; future is closed', () {
    expect(programDayOpen(3, 10, premium: false), isTrue);
    expect(programDayOpen(4, 10, premium: false), isFalse);
    expect(programDayOpen(4, 10, premium: true), isTrue);
    expect(programDayOpen(11, 10, premium: true), isFalse);
  });

  test('done days persist and toggle', () async {
    final c = ProgramController();
    await c.load();
    await c.toggle(1);
    await c.toggle(2);
    await c.toggle(1);
    final again = ProgramController();
    await again.load();
    expect(again.done, {2});
    await again.clear();
    expect(again.done, isEmpty);
  });

  test('all 30 days have a title and a task in every language', () {
    for (final lang in ['ru', 'en', 'kk']) {
      final arb =
          jsonDecode(File('lib/l10n/app_$lang.arb').readAsStringSync())
              as Map<String, dynamic>;
      for (var d = 1; d <= programLength; d++) {
        expect(
          (arb['pg${d}T'] as String).trim(),
          isNotEmpty,
          reason: '$lang $d',
        );
        expect(
          (arb['pg${d}B'] as String).trim(),
          isNotEmpty,
          reason: '$lang $d',
        );
      }
    }
  });
}
