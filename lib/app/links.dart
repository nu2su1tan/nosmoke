import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

/// Политика конфиденциальности. Обязательна для App Store / Google Play:
/// flutter build ... --dart-define=PRIVACY_URL=https://...
/// Без адреса ссылки в приложении скрыты.
const privacyPolicyUrl = String.fromEnvironment('PRIVACY_URL');

/// Условия использования. По умолчанию — стандартное лицензионное
/// соглашение Apple (EULA), его принимают и в App Store, и в Google Play.
const termsOfUseUrl = String.fromEnvironment(
  'TERMS_URL',
  defaultValue:
      'https://www.apple.com/legal/internet-services/itunes/dev/stdeula/',
);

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

/// Ссылка «скачать NoSmoke» для тех, кому отправили карточку. Страница
/// (docs/get.html на GitHub Pages) сама открывает App Store или Google Play
/// в зависимости от телефона получателя.
const appDownloadUrl = 'https://nu2su1tan.github.io/nosmoke/get';

/// Та же ссылка без схемы — короче, чтобы напечатать на карточке.
const appDownloadLabel = 'nu2su1tan.github.io/nosmoke/get';
