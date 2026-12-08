import 'dart:async';
import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

/// Запись и воспроизведение голосового послания себе. Файл один и хранится
/// только на устройстве.
abstract class VoiceService {
  /// Начинает запись. false — нет доступа к микрофону.
  Future<bool> startRecording();

  /// Останавливает запись. При [keep] новая запись заменяет прежнюю,
  /// иначе выбрасывается, а прежнее послание остаётся. true — сохранено.
  Future<bool> stopRecording({required bool keep});

  Future<void> play();
  Future<void> stopPlaying();

  /// Срабатывает, когда послание доиграло до конца.
  Stream<void> get playbackDone;

  Future<void> delete();
}

class DeviceVoiceService implements VoiceService {
  DeviceVoiceService();

  AudioRecorder? _recorder;
  AudioPlayer? _player;

  AudioPlayer get _p => _player ??= AudioPlayer();

  static Future<String> _path({bool draft = false}) async {
    final dir = await getApplicationDocumentsDirectory();
    return '${dir.path}/voice_message${draft ? '_new' : ''}.m4a';
  }

  @override
  Future<bool> startRecording() async {
    try {
      final r = _recorder ??= AudioRecorder();
      if (!await r.hasPermission()) return false;
      await r.start(
        const RecordConfig(encoder: AudioEncoder.aacLc),
        path: await _path(draft: true),
      );
      return true;
    } catch (e) {
      debugPrint('Voice recording failed: $e');
      return false;
    }
  }

  @override
  Future<bool> stopRecording({required bool keep}) async {
    try {
      final path = await _recorder?.stop();
      if (path == null) return false;
      final draft = File(path);
      if (!draft.existsSync()) return false;
      if (!keep) {
        await draft.delete();
        return false;
      }
      await draft.rename(await _path());
      return true;
    } catch (e) {
      debugPrint('Voice stop failed: $e');
      return false;
    }
  }

  @override
  Future<void> play() async {
    try {
      await _p.stop();
      await _p.play(DeviceFileSource(await _path()));
    } catch (e) {
      debugPrint('Voice playback failed: $e');
    }
  }

  @override
  Future<void> stopPlaying() async {
    try {
      await _player?.stop();
    } catch (e) {
      debugPrint('Voice stop playback failed: $e');
    }
  }

  @override
  Stream<void> get playbackDone => _p.onPlayerComplete;

  @override
  Future<void> delete() async {
    try {
      final f = File(await _path());
      if (f.existsSync()) await f.delete();
    } catch (e) {
      debugPrint('Voice delete failed: $e');
    }
  }
}
