import 'package:flutter/cupertino.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nosmoke/app/app.dart';
import 'package:nosmoke/features/helper/presentation/helper_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/fakes.dart';

void main() {
  useRussianLocale();

  testWidgets('onboarding: helper mode shows numbers and shares them', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 3000);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final sharer = FakeSharer();
    final analytics = FakeAnalytics();
    await tester.pumpWidget(
      NoSmokeApp(
        services: makeServices(sharer: sharer, analytics: analytics),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('helper-link')));
    await tester.pumpAndSettle();
    expect(find.byType(HelperScreen), findsOneWidget);
    expect(find.text('Помочь бросить'), findsOneWidget);

    // 15 сигарет по 2000 за 20 = 1500 в день, 45000 в месяц.
    expect(find.text('45\u00A0000'), findsOneWidget);

    await tester.tap(find.byKey(const Key('helper-share')));
    await tester.pump();
    expect(sharer.shared, hasLength(1));
    expect(sharer.shared.single, contains('NoSmoke'));
    expect(
      analytics.events,
      [
        'onboarding_step {step: 0}'.replaceAll(' {step: 0}', ''),
        'helper_opened',
        'helper_shared',
      ].sublist(1),
    );

    await tester.tap(find.byIcon(CupertinoIcons.chevron_back));
    await tester.pumpAndSettle();
    expect(find.byType(HelperScreen), findsNothing);
  });
}
