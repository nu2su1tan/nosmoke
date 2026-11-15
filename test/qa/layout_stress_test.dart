import 'package:flutter/cupertino.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nosmoke/app/app.dart';
import 'package:nosmoke/core/ui/app_button.dart';
import 'package:nosmoke/core/ui/app_segmented.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/fakes.dart';

/// QA: проходим все экраны при разных языках, размерах экрана и масштабе
/// шрифта. Любая ошибка вёрстки (overflow) или исключение валит тест.
class _Case {
  const _Case(
    this.name,
    this.locale,
    this.size,
    this.scale, {
    this.dark = false,
  });
  final String name;
  final Locale locale;
  final Size size;
  final double scale;
  final bool dark;
}

const _small = Size(320, 568); // iPhone SE
const _normal = Size(390, 844);

final _cases = [
  for (final l in const [Locale('en'), Locale('ru'), Locale('kk')])
    for (final (size, scale) in [
      (_small, 1.0),
      (_small, 1.6),
      (_normal, 1.0),
      (_normal, 2.0),
    ])
      _Case(
        '${l.languageCode} ${size.width.toInt()}x${size.height.toInt()} x$scale',
        l,
        size,
        scale,
      ),
  const _Case('en dark small', Locale('en'), _small, 1.3, dark: true),
];

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 120));
  }
}

final _found = <String>[];
final _pending = <String>[];
String _case = '';

void _hook(WidgetTester tester) {
  final seen = <String>{};
  FlutterError.onError = (d) {
    final first = d.exceptionAsString().split('\n').first;
    if (!seen.add(first)) return;
    final text = d.toString();
    final amount = RegExp(
      r'overflowed by ([\d.]+) pixels on the (\w+)',
    ).firstMatch(first);
    final loc =
        RegExp(r'(lib/[\w/]+\.dart:\d+)').firstMatch(text)?.group(1) ?? '?';
    _pending.add(
      amount == null
          ? 'ERROR ${first.length > 80 ? first.substring(0, 80) : first} @ $loc'
          : 'OVERFLOW ${amount.group(2)} ${amount.group(1)}px @ $loc',
    );
  };
}

/// Оборачивает тест: любые ошибки (в том числе исключения в самом сценарии)
/// собираются в отчёт, а не обрывают проход.
void _qa(
  String name,
  String caseName,
  Future<void> Function(WidgetTester) body,
) {
  testWidgets(name, (tester) async {
    final old = FlutterError.onError;
    final before = _found.length;
    _hook(tester);
    _case = caseName;
    try {
      await body(tester);
      _flush('end');
    } catch (e) {
      _flush('before exception');
      _found.add('EXCEPTION ${e.toString().split('\n').first} ($_case)');
    } finally {
      FlutterError.onError = old;
    }
    // Любое переполнение или исключение на любом экране — это дефект.
    expect(_found.skip(before), isEmpty, reason: name);
  });
}

void _flush(String where) {
  for (final e in _pending) {
    _found.add('$e [after $where] ($_case)');
  }
  _pending.clear();
}

void _noErrors(WidgetTester tester, String where) {
  _flush(where);
  tester.takeException();
}

Future<void> _tapTab(WidgetTester tester, int index, String where) async {
  final bar = find.byType(CupertinoTabBar);
  final item = find.descendant(of: bar, matching: find.byType(Icon));
  // каждая вкладка = одна иконка в панели
  await tester.tap(item.at(index), warnIfMissed: false);
  await _settle(tester);
  _noErrors(tester, where);
}

void main() {
  tearDownAll(() {
    final g = <String, int>{};
    for (final f in _found) {
      final k = f.replaceAll(RegExp(r' \([^)]*\)$'), '');
      g[k] = (g[k] ?? 0) + 1;
    }
    // ignore: avoid_print
    print(
      'QA-REPORT\n${(g.entries.toList()..sort((a, b) => b.value.compareTo(a.value))).map((e) => '${e.value}x ${e.key}').join('\n')}',
    );
  });

  for (final c in _cases) {
    _qa('onboarding + helper: ${c.name}', c.name, (tester) async {
      final d = tester.platformDispatcher;
      d.localesTestValue = [c.locale];
      d.localeTestValue = c.locale;
      d.textScaleFactorTestValue = c.scale;
      addTearDown(d.clearAllTestValues);
      tester.view.physicalSize = c.size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      SharedPreferences.setMockInitialValues({});
      await tester.pumpWidget(NoSmokeApp(services: makeServices()));
      await _settle(tester);
      _noErrors(tester, 'welcome');

      // режим помощи
      await tester.ensureVisible(find.byKey(const Key('helper-link')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('helper-link')));
      await _settle(tester);
      _noErrors(tester, 'helper');
      await tester.drag(
        find.byType(SingleChildScrollView).first,
        const Offset(0, -2000),
      );
      await _settle(tester);
      _noErrors(tester, 'helper scrolled');
      await tester.tap(find.byIcon(CupertinoIcons.chevron_back));
      await _settle(tester);

      // все шаги онбординга
      for (var i = 1; i <= 5; i++) {
        final btn = find.byType(AppButton);
        // валюту выбираем, если кнопка заблокирована
        if (tester.widget<AppButton>(btn).onPressed == null) {
          await tester.tap(find.text('₸').first, warnIfMissed: false);
          await tester.pump();
        }
        await tester.tap(btn, warnIfMissed: false);
        await _settle(tester);
        _noErrors(tester, 'onboarding step $i');
      }
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    });

    _qa('app screens: ${c.name}', c.name, (tester) async {
      final d = tester.platformDispatcher;
      d.localesTestValue = [c.locale];
      d.localeTestValue = c.locale;
      d.textScaleFactorTestValue = c.scale;
      if (c.dark) d.platformBrightnessTestValue = Brightness.dark;
      addTearDown(d.clearAllTestValues);
      tester.view.physicalSize = c.size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final profile = makeProfile(
        quitDate: DateTime.now().subtract(const Duration(days: 40)),
        motivationText: 'My family',
        currency: '₸',
      );
      SharedPreferences.setMockInitialValues({'profile_v1': profile.encode()});
      await tester.pumpWidget(NoSmokeApp(services: makeServices()));
      await _settle(tester);
      _noErrors(tester, 'home');
      await tester.drag(
        find.byType(Scrollable).first,
        const Offset(0, -3000),
        warnIfMissed: false,
      );
      await _settle(tester);
      _noErrors(tester, 'home scrolled');
      await tester.drag(
        find.byType(Scrollable).first,
        const Offset(0, 3000),
        warnIfMissed: false,
      );
      await _settle(tester);

      // SOS
      await tester.tap(
        find.byIcon(CupertinoIcons.exclamationmark_circle_fill),
        warnIfMissed: false,
      );
      await _settle(tester);
      _noErrors(tester, 'sos');
      await tester.drag(
        find.byType(Scrollable).last,
        const Offset(0, -3000),
        warnIfMissed: false,
      );
      await _settle(tester);
      _noErrors(tester, 'sos scrolled');
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    });

    _qa('tabs: ${c.name}', c.name, (tester) async {
      final d = tester.platformDispatcher;
      d.localesTestValue = [c.locale];
      d.localeTestValue = c.locale;
      d.textScaleFactorTestValue = c.scale;
      if (c.dark) d.platformBrightnessTestValue = Brightness.dark;
      addTearDown(d.clearAllTestValues);
      tester.view.physicalSize = c.size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final profile = makeProfile(
        quitDate: DateTime.now().subtract(const Duration(days: 40)),
        motivationText: 'My family',
      );
      SharedPreferences.setMockInitialValues({'profile_v1': profile.encode()});
      await tester.pumpWidget(NoSmokeApp(services: makeServices()));
      await _settle(tester);
      for (var tab = 1; tab <= 4; tab++) {
        await _tapTab(tester, tab, 'tab $tab');
        final sc = find.byType(Scrollable);
        if (sc.evaluate().isNotEmpty) {
          await tester.drag(
            sc.first,
            const Offset(0, -3000),
            warnIfMissed: false,
          );
          await _settle(tester);
          _noErrors(tester, 'tab $tab scrolled');
        }
      }
      // Здоровье: подвкладки
      await _tapTab(tester, 2, 'health');
      for (final i in [1, 2, 0]) {
        final seg = find.byType(AppSegmented);
        if (seg.evaluate().isEmpty) break;
        final w = tester.getRect(seg.first);
        await tester.tapAt(
          Offset(w.left + w.width * (0.17 + 0.33 * i), w.center.dy),
        );
        await _settle(tester);
        _noErrors(tester, 'health sub-tab $i');
      }
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    });
  }
}
