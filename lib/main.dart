import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app/app.dart';
import 'app/session.dart';
import 'core/services/analytics_service.dart';
import 'features/notifications/data/notification_service.dart';
import 'l10n/tr.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Лицензия шрифта PT Sans (PDF-отчёт) в «Лицензиях» приложения.
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks([
      'PT Sans',
    ], await rootBundle.loadString('assets/fonts/OFL.txt'));
  });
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
