import 'package:flutter/widgets.dart';

/// Язык интерфейса: по системе или выбранный вручную.
enum AppLanguage {
  system(null),
  ru(Locale('ru')),
  kk(Locale('kk')),
  en(Locale('en'));

  const AppLanguage(this.locale);

  /// null — язык устройства.
  final Locale? locale;

  /// Названия языков пишутся на самих языках и не переводятся: так человек
  /// найдёт свой язык, даже если сейчас интерфейс на незнакомом.
  String? get nativeName => switch (this) {
    AppLanguage.system => null,
    AppLanguage.ru => 'Русский',
    AppLanguage.kk => 'Қазақша',
    AppLanguage.en => 'English',
  };

  static AppLanguage fromName(String? name) => AppLanguage.values.firstWhere(
    (l) => l.name == name,
    orElse: () => AppLanguage.system,
  );
}
