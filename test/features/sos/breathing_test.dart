import 'package:flutter_test/flutter_test.dart';
import 'package:nosmoke/features/sos/data/sos_prefs_controller.dart';
import 'package:nosmoke/features/sos/domain/breathing.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('cycles and patterns', () {
    expect(BreathingTechnique.calm.cycle, 10);
    expect(BreathingTechnique.box.cycle, 16);
    expect(BreathingTechnique.relax478.cycle, 19);
    expect(BreathingTechnique.relax478.pattern, '4-7-8');
    expect(BreathingTechnique.calm.free, isTrue);
    expect(BreathingTechnique.box.free, isFalse);
  });

  test('phase at a point of the cycle', () {
    const box = BreathingTechnique.box;
    expect(box.at(0).$1, BreathPhase.inhale);
    expect(box.at(0.3).$1, BreathPhase.holdFull); // 4.8 с
    expect(box.at(0.6).$1, BreathPhase.exhale); // 9.6 с
    expect(box.at(0.9).$1, BreathPhase.holdEmpty); // 14.4 с
    expect(BreathingTechnique.calm.at(0.5).$1, BreathPhase.exhale);
  });

  test('circle grows on inhale, stays on hold, shrinks on exhale', () {
    const t = BreathingTechnique.relax478;
    expect(t.scaleAt(0), 0);
    expect(t.scaleAt(2 / 19), closeTo(0.5, 1e-9));
    expect(t.scaleAt(6 / 19), 1); // задержка
    expect(t.scaleAt(15 / 19), closeTo(0.5, 1e-9)); // середина выдоха
    expect(BreathingTechnique.box.scaleAt(0.95), 0);
  });

  test('prefs: technique and tips persist; tips are capped', () async {
    final p = SosPrefsController();
    await p.load();
    expect(p.technique, BreathingTechnique.calm);
    await p.setTechnique(BreathingTechnique.box);
    for (var i = 0; i < 7; i++) {
      await p.addTip('Совет $i');
    }
    await p.addTip('   ');
    expect(p.tips, hasLength(SosPrefsController.maxTips));
    await p.removeTip(0);

    final again = SosPrefsController();
    await again.load();
    expect(again.technique, BreathingTechnique.box);
    expect(again.tips.first, 'Совет 1');

    await again.clear();
    final cleared = SosPrefsController();
    await cleared.load();
    expect(cleared.technique, BreathingTechnique.calm);
    expect(cleared.tips, isEmpty);
  });
}
