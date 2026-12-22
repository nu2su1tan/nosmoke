import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

/// Политика конфиденциальности. Обязательна для App Store / Google Play:
/// flutter build ... --dart-define=PRIVACY_URL=https://...
/// Без адреса ссылки в приложении скрыты.
const privacyPolicyUrl = String.fromEnvironment('PRIVACY_URL');

/// Открывает ссылку во внешнем браузере. false — не удалось.
Future<bool> openExternalUrl(String url) async {
  try {
    return await launchUrl(
      Uri.parse(url),
      mode: LaunchMode.externalApplication,
    );
  } catch (e) {
    debugPrint('Open url failed: $e');
    return false;
  }
}
