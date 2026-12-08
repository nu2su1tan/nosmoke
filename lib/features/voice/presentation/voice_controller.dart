import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/voice_service.dart';

/// Записанное послание: длина и когда записано.
class VoiceMessage {
  const VoiceMessage({required this.seconds, required this.recordedAt});

  final int seconds;
  final DateTime recordedAt;

  Map<String, dynamic> toJson() => {
    'seconds': seconds,
    'recordedAt': recordedAt.toIso8601String(),
  };

  factory VoiceMessage.fromJson(Map<String, dynamic> j) => VoiceMessage(
    seconds: j['seconds'] as int,
    recordedAt: DateTime.parse(j['recordedAt'] as String),
  );
}

enum VoiceState { idle, recording, playing }

/// Голосовое послание себе (запись — NoSmoke+, прослушивание — всегда).
class VoiceController extends ChangeNotifier {
  VoiceController(this._service) {
    _done = _service.playbackDone.listen((_) => _setState(VoiceState.idle));
  }

  static const _key = 'voice_v1';

  /// Запись останавливается сама через столько секунд.
  static const maxSeconds = 90;

  /// Слишком короткая запись — скорее всего, случайное нажатие.
  static const minSeconds = 2;

  final VoiceService _service;
  StreamSubscription<void>? _done;
  Timer? _tick;

  VoiceMessage? _message;
  VoiceState _state = VoiceState.idle;
  int _elapsed = 0;

  VoiceMessage? get message => _message;
  VoiceState get state => _state;

  /// Секунд записи (во время записи).
  int get elapsed => _elapsed;

  Future<void> load() async {
    final raw = (await SharedPreferences.getInstance()).getString(_key);
    if (raw != null) {
      _message = VoiceMessage.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    }
    notifyListeners();
  }

  /// false — нет доступа к микрофону.
  Future<bool> startRecording() async {
    if (_state == VoiceState.playing) await stopPlaying();
    if (!await _service.startRecording()) return false;
    _elapsed = 0;
    _setState(VoiceState.recording);
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      _elapsed++;
      notifyListeners();
      if (_elapsed >= maxSeconds) stopRecording();
    });
    return true;
  }

  Future<void> stopRecording() async {
    if (_state != VoiceState.recording) return;
    _tick?.cancel();
    _setState(VoiceState.idle);
    final saved = await _service.stopRecording(keep: _elapsed >= minSeconds);
    if (!saved) return;
    _message = VoiceMessage(seconds: _elapsed, recordedAt: DateTime.now());
    notifyListeners();
    await (await SharedPreferences.getInstance()).setString(
      _key,
      jsonEncode(_message!.toJson()),
    );
  }

  Future<void> play() async {
    if (_message == null || _state == VoiceState.recording) return;
    _setState(VoiceState.playing);
    await _service.play();
  }

  Future<void> stopPlaying() async {
    await _service.stopPlaying();
    _setState(VoiceState.idle);
  }

  Future<void> clear() async {
    _tick?.cancel();
    if (_state == VoiceState.recording) {
      await _service.stopRecording(keep: false);
    }
    if (_state == VoiceState.playing) await _service.stopPlaying();
    _state = VoiceState.idle;
    _message = null;
    notifyListeners();
    await _service.delete();
    await (await SharedPreferences.getInstance()).remove(_key);
  }

  bool _disposed = false;

  @override
  void notifyListeners() {
    // Остановка звука асинхронная и может завершиться после закрытия экрана.
    if (!_disposed) super.notifyListeners();
  }

  void _setState(VoiceState s) {
    _state = s;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _tick?.cancel();
    _done?.cancel();
    if (_state == VoiceState.recording) _service.stopRecording(keep: false);
    if (_state == VoiceState.playing) _service.stopPlaying();
    super.dispose();
  }
}
