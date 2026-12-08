import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nosmoke/app/session.dart';
import 'package:nosmoke/features/sos/presentation/sos_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/fakes.dart';

void main() {
  late FakeHealthSource health;
  late Session s;
  final t0 = DateTime(2026, 12, 8, 21);

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    health = FakeHealthSource();
    s = await Session.start(makeProfile(), makeServices(health: health));
  });

  tearDown(() {
    s.dispose();
    debugDefaultTargetPlatformOverride = null;
  });

  test('logs 30+ seconds of SOS on iPhone when turned on', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    await s.sosPrefs.setLogToHealth(true);
    await logBreathing(s, t0, t0.add(const Duration(minutes: 3)));
    await logBreathing(s, t0, t0.add(const Duration(seconds: 20)));
    expect(health.mindful, [const Duration(minutes: 3)]);
  });

  test('nothing is logged when it is off or not on iPhone', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    await logBreathing(s, t0, t0.add(const Duration(minutes: 3)));
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    await s.sosPrefs.setLogToHealth(true);
    await logBreathing(s, t0, t0.add(const Duration(minutes: 3)));
    expect(health.mindful, isEmpty);
  });
}
