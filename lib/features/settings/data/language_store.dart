import 'package:shared_preferences/shared_preferences.dart';

import '../domain/app_language.dart';

/// Выбранный язык интерфейса. Хранится отдельно от профиля и не стирается
/// при «Начать заново»: язык — настройка устройства, а не данные о курении.
class LanguageStore {
  static const _key = 'app_language_v1';

  Future<AppLanguage> load() async {
    final prefs = await SharedPreferences.getInstance();
    return AppLanguage.fromName(prefs.getString(_key));
  }

  Future<void> save(AppLanguage language) async {
    final prefs = await SharedPreferences.getInstance();
    if (language == AppLanguage.system) {
      await prefs.remove(_key);
    } else {
      await prefs.setString(_key, language.name);
    }
  }
}
