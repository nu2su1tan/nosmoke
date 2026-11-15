import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nosmoke/app/app.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/fakes.dart';

void main() {
  useRussianLocale();

  testWidgets('share card: shows the streak and shares a PNG', (tester) async {
    tester.view.physicalSize = const Size(900, 2600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final profile = makeProfile(
      quitDate: DateTime.now().subtract(const Duration(days: 3)),
    );
    SharedPreferences.setMockInitialValues({'profile_v1': profile.encode()});
    final sharer = FakeSharer();
    await tester.pumpWidget(NoSmokeApp(services: makeServices(sharer: sharer)));
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 120));
    }

    await tester.tap(find.byKey(const Key('share-card-row')));
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 120));
    }
    expect(find.byKey(const Key('share-days')), findsOneWidget);
    expect(tester.widget<Text>(find.byKey(const Key('share-days'))).data, '3');

    // Снимок картинки идёт через движок, поэтому вне «поддельных часов» теста.
    await tester.runAsync(() async {
      await tester.tap(find.byKey(const Key('share-card-send')));
      await Future<void>.delayed(const Duration(milliseconds: 500));
    });
    await tester.pump();
    expect(sharer.images, hasLength(1));
    expect(sharer.images.single, greaterThan(1000));

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });
}
