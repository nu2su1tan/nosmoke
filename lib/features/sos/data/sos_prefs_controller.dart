import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/breathing.dart';

/// Настройки SOS: техника дыхания и свои советы (NoSmoke+).
class SosPrefsController extends ChangeNotifier {
  static const _key = 'sos_prefs_v1';

  /// Больше советов в SOS не помещается без прокрутки.
  static const maxTips = 5;

  BreathingTechnique _technique = BreathingTechnique.calm;
  List<String> _tips = const [];
  bool _logToHealth = false;

  /// Записывать дыхание из SOS в Apple Health.
  bool get logToHealth => _logToHealth;

  Future<void> setLogToHealth(bool v) async {
    _logToHealth = v;
    await _save();
  }

  BreathingTechnique get technique => _technique;
  List<String> get tips => _tips;

  Future<void> load() async {
    final raw = (await SharedPreferences.getInstance()).getString(_key);
    if (raw != null) {
      final j = jsonDecode(raw) as Map<String, dynamic>;
      _technique =
          BreathingTechnique.values.asNameMap()[j['technique']] ??
          BreathingTechnique.calm;
      _tips = [for (final t in (j['tips'] as List? ?? const [])) t as String];
      _logToHealth = j['health'] as bool? ?? false;
    }
    notifyListeners();
  }

  Future<void> setTechnique(BreathingTechnique t) async {
    _technique = t;
    await _save();
  }

  Future<void> addTip(String tip) async {
    final t = tip.trim();
    if (t.isEmpty || _tips.length >= maxTips) return;
    _tips = [..._tips, t];
    await _save();
  }

  Future<void> removeTip(int index) async {
    _tips = [..._tips]..removeAt(index);
    await _save();
  }

  Future<void> clear() async {
    _technique = BreathingTechnique.calm;
    _tips = const [];
    _logToHealth = false;
    notifyListeners();
    await (await SharedPreferences.getInstance()).remove(_key);
  }

  Future<void> _save() async {
    notifyListeners();
    await (await SharedPreferences.getInstance()).setString(
      _key,
      jsonEncode({
        'technique': _technique.name,
        'tips': _tips,
        'health': _logToHealth,
      }),
    );
  }
}
