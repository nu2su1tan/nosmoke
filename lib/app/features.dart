/// Сообщество (лента, близкие, сервер) скрыто, пока нет сервера.
/// Включается при сборке: flutter build ... --dart-define=COMMUNITY=true
const communityEnabled = bool.fromEnvironment('COMMUNITY');

/// Firebase Analytics включается только при сборке с флагом и настроенными
/// файлами google-services.json / GoogleService-Info.plist (см. docs/analytics.md):
/// flutter build ... --dart-define=FIREBASE=true
/// Без флага приложение не обращается к Firebase и работать не мешает.
const firebaseEnabled = bool.fromEnvironment('FIREBASE');
