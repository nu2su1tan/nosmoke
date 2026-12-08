import 'dart:convert';
import 'dart:ui' show Locale;

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/ui/app_colors.dart';
import '../data/app_icon_service.dart';

/// Цветовая тема и иконка (NoSmoke+). Живёт на уровне приложения, а не
/// сессии: тема нужна ещё до входа в профиль.
class AppearanceController extends ChangeNotifier {
  AppearanceController(this.icons);

  static const _key = 'appearance_v1';
  static const _langKey = 'language_v1';

  /// Языки, на которые переведено приложение.
  static const languages = ['en', 'ru', 'kk'];

  final AppIconService icons;
  AppPalette _palette = AppPalette.paper;
  AppIconChoice _icon = AppIconChoice.classic;
  String? _language;

  AppPalette get palette => _palette;
  AppIconChoice get icon => _icon;

  /// Язык, выбранный в приложении; null — как на устройстве.
  String? get language => _language;
  Locale? get locale => _language == null ? null : Locale(_language!);

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final lang = prefs.getString(_langKey);
    _language = languages.contains(lang) ? lang : null;
    final raw = prefs.getString(_key);
    if (raw != null) {
      final j = jsonDecode(raw) as Map<String, dynamic>;
      _palette =
          AppPalette.values.asNameMap()[j['palette']] ?? AppPalette.paper;
      _icon =
          AppIconChoice.values.asNameMap()[j['icon']] ?? AppIconChoice.classic;
    }
    notifyListeners();
  }

  Future<void> setPalette(AppPalette p) async {
    _palette = p;
    await _save();
  }

  /// false — система не дала сменить иконку.
  Future<bool> setIcon(AppIconChoice i) async {
    if (!await icons.set(i)) return false;
    _icon = i;
    await _save();
    return true;
  }

  /// null — вернуть язык устройства.
  Future<void> setLanguage(String? code) async {
    if (code != null && !languages.contains(code)) return;
    _language = code;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    if (code == null) {
      await prefs.remove(_langKey);
    } else {
      await prefs.setString(_langKey, code);
    }
  }

  /// Сброс при «Начать заново». Язык остаётся: это не данные о курении.
  Future<void> reset() async {
    if (_icon != AppIconChoice.classic) await icons.set(AppIconChoice.classic);
    _palette = AppPalette.paper;
    _icon = AppIconChoice.classic;
    notifyListeners();
    await (await SharedPreferences.getInstance()).remove(_key);
  }

  Future<void> _save() async {
    notifyListeners();
    await (await SharedPreferences.getInstance()).setString(
      _key,
      jsonEncode({'palette': _palette.name, 'icon': _icon.name}),
    );
  }
}
