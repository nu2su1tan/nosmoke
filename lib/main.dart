import 'package:flutter/material.dart';

import 'app/app.dart';
import 'app/session.dart';
import 'core/services/analytics_service.dart';
import 'features/notifications/data/notification_service.dart';
import 'l10n/tr.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final analytics = await createAnalytics(countryCode: deviceCountryCode());
  runApp(
    NoSmokeApp(
      services: Services(
        notifications: LocalNotificationService(),
        analytics: analytics,
      ),
    ),
  );
}
