import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nosmoke/app/app.dart';
import 'package:nosmoke/core/ui/app_button.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/fakes.dart';

Future<(FakeNotificationService, FakeAnalytics)> _finishOnboarding(
  WidgetTester tester, {
  required bool reminders,
}) async {
  tester.view.physicalSize = const Size(1200, 3000);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({});
  final notifications = FakeNotificationService();
  final analytics = FakeAnalytics();
  await tester.pumpWidget(
    NoSmokeApp(
      services: makeServices(
        notifications: notifications,
        analytics: analytics,
      ),
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.byType(AppButton)); // начать
  await tester.pumpAndSettle();
  await tester.tap(find.byType(AppButton)); // привычка
  await tester.pumpAndSettle();
  await pickCurrency(tester, code: 'RUB');
  await tester.tap(find.byType(AppButton)); // цена
  await tester.pumpAndSettle();
  await tester.tap(find.byType(AppButton)); // почему
  await tester.pumpAndSettle();
  await tester.tap(find.byType(AppButton)); // когда тянет
  await tester.pumpAndSettle();
  await tester.tap(find.byType(AppButton)); // способ
  await tester.pumpAndSettle();
  if (!reminders) {
    await tester.tap(find.byKey(const Key('onb-reminders')));
    await tester.pump();
  }
  await tester.tap(find.byType(AppButton)); // я готов
  await tester.pump(const Duration(milliseconds: 300));
  await tester.pump(const Duration(milliseconds: 300));
  return (notifications, analytics);
}

void main() {
  useRussianLocale();

  testWidgets('onboarding asks for reminders by default', (tester) async {
    final (n, a) = await _finishOnboarding(tester, reminders: true);
    expect(n.permissionRequests, 1);
    expect(a.events, contains('onboarding_step {step: 5}'));
    expect(a.events, contains('onboarding_done {reminders: true}'));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('onboarding respects turning reminders off', (tester) async {
    final (n, a) = await _finishOnboarding(tester, reminders: false);
    expect(n.permissionRequests, 0);
    expect(a.events, contains('onboarding_done {reminders: false}'));
    await tester.pumpWidget(const SizedBox());
  });
}
