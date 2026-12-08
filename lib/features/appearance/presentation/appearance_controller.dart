import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/ui/app_colors.dart';
import '../data/app_icon_service.dart';

/// Цветовая тема и иконка (NoSmoke+). Живёт на уровне приложения, а не
/// сессии: тема нужна ещё до входа в профиль.
class AppearanceController extends ChangeNotifier {
  AppearanceController(this.icons);

  static const _key = 'appearance_v1';

  final AppIconService icons;
  AppPalette _palette = AppPalette.paper;
  AppIconChoice _icon = AppIconChoice.classic;

  AppPalette get palette => _palette;
  AppIconChoice get icon => _icon;

  Future<void> load() async {
    final raw = (await SharedPreferences.getInstance()).getString(_key);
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

  /// Сброс при «Начать заново».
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
