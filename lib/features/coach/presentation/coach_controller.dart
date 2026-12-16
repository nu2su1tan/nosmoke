import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/network/api_client.dart';
import '../../../core/utils/formatters.dart';
import '../../../l10n/tr.dart';
import '../data/coach_service.dart';
import '../domain/coach.dart';

enum CoachSend { sent, needsConsent, limit, offline }

/// Один разговор с коучем (живёт, пока открыт экран). Согласие и счётчик
/// бесплатных сообщений за день хранятся на телефоне.
class CoachController extends ChangeNotifier {
  CoachController({
    required this.remote,
    required this.context,
    required this.unlimited,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  static const _consentKey = 'coach_consent_v1';
  static const _usageKey = 'coach_usage_v1';

  /// Коуч на сервере или null, если сервер не подключён.
  final CoachService? Function() remote;
  final String Function() context;
  final bool Function() unlimited;
  final DateTime Function() _clock;

  final List<CoachMessage> _messages = [];
  bool _sending = false;
  bool _consent = false;
  int _used = 0;
  String _usedDay = '';

  List<CoachMessage> get messages => List.unmodifiable(_messages);
  bool get sending => _sending;
  bool get consent => _consent;

  String get _today => dateOnly(_clock()).toIso8601String();

  /// Сколько бесплатных ответов осталось сегодня (null — без ограничений).
  int? get freeLeft {
    if (unlimited()) return null;
    final used = _usedDay == _today ? _used : 0;
    return (freeCoachPerDay - used).clamp(0, freeCoachPerDay);
  }

  Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    _consent = p.getBool(_consentKey) ?? false;
    final raw = p.getString(_usageKey);
    if (raw != null) {
      final j = jsonDecode(raw) as Map<String, dynamic>;
      _usedDay = j['day'] as String? ?? '';
      _used = j['n'] as int? ?? 0;
    }
    notifyListeners();
  }

  Future<void> allow() async {
    _consent = true;
    notifyListeners();
    await (await SharedPreferences.getInstance()).setBool(_consentKey, true);
  }

  Future<CoachSend> send(String text) async {
    final t = text.trim();
    if (t.isEmpty || _sending) return CoachSend.sent;
    // Кризис важнее лимитов и сети: отвечаем сразу.
    if (isCrisisMessage(t)) {
      _messages
        ..add(CoachMessage(CoachRole.user, t))
        ..add(CoachMessage(CoachRole.assistant, tr.coCrisis));
      notifyListeners();
      return CoachSend.sent;
    }
    final service = remote();
    if (service == null) return CoachSend.offline;
    if (!_consent) return CoachSend.needsConsent;
    if (freeLeft == 0) return CoachSend.limit;

    _messages.add(CoachMessage(CoachRole.user, t));
    _sending = true;
    notifyListeners();
    try {
      final reply = await service.reply(List.of(_messages), context());
      _messages.add(CoachMessage(CoachRole.assistant, reply));
      await _count();
    } on ApiException catch (e) {
      // 402: бесплатные ответы кончились по счёту сервера (например, после
      // переустановки локальный счётчик пустой). Показываем пейвол.
      if (e.status == 402 && !unlimited()) {
        _messages.removeLast();
        return CoachSend.limit;
      }
      _messages.add(CoachMessage(CoachRole.assistant, tr.coError, error: true));
    } catch (_) {
      _messages.add(CoachMessage(CoachRole.assistant, tr.coError, error: true));
    } finally {
      _sending = false;
      notifyListeners();
    }
    return CoachSend.sent;
  }

  Future<void> _count() async {
    final day = _today;
    _used = _usedDay == day ? _used + 1 : 1;
    _usedDay = day;
    await (await SharedPreferences.getInstance()).setString(
      _usageKey,
      jsonEncode({'day': day, 'n': _used}),
    );
  }

  static Future<void> clearStored() async {
    final p = await SharedPreferences.getInstance();
    await p.remove(_consentKey);
    await p.remove(_usageKey);
  }
}
