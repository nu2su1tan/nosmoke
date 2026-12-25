/// Firebase Analytics включается только при сборке с флагом и настроенными
/// файлами google-services.json / GoogleService-Info.plist (см. docs/analytics.md):
/// flutter build ... --dart-define=FIREBASE=true
/// Без флага приложение не обращается к Firebase и работать не мешает.
const firebaseEnabled = bool.fromEnvironment('FIREBASE');
