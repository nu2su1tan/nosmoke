import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nosmoke/features/voice/presentation/voice_controller.dart';
import 'package:nosmoke/features/voice/presentation/voice_widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/fakes.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('records, saves length and date, reloads', () {
    fakeAsync((async) {
      final svc = FakeVoiceService();
      final c = VoiceController(svc);
      c.load();
      async.flushMicrotasks();
      c.startRecording();
      async.flushMicrotasks();
      expect(c.state, VoiceState.recording);
      async.elapse(const Duration(seconds: 12));
      expect(c.elapsed, 12);
      c.stopRecording();
      async.flushMicrotasks();
      expect(c.state, VoiceState.idle);
      expect(c.message!.seconds, 12);
      expect(svc.hasFile, isTrue);

      final again = VoiceController(svc);
      again.load();
      async.flushMicrotasks();
      expect(again.message!.seconds, 12);
    });
  });

  test('an accidental short take keeps the previous message', () {
    fakeAsync((async) {
      final c = VoiceController(FakeVoiceService());
      c.startRecording();
      async.flushMicrotasks();
      async.elapse(const Duration(seconds: 20));
      c.stopRecording();
      async.flushMicrotasks();
      c.startRecording();
      async.flushMicrotasks();
      async.elapse(const Duration(seconds: 1));
      c.stopRecording();
      async.flushMicrotasks();
      expect(c.message!.seconds, 20);
    });
  });

  test('recording stops by itself at the limit', () {
    fakeAsync((async) {
      final c = VoiceController(FakeVoiceService());
      c.startRecording();
      async.flushMicrotasks();
      async.elapse(const Duration(seconds: VoiceController.maxSeconds + 5));
      expect(c.state, VoiceState.idle);
      expect(c.message!.seconds, VoiceController.maxSeconds);
    });
  });

  test('no microphone access: nothing starts', () async {
    final c = VoiceController(FakeVoiceService()..micAllowed = false);
    expect(await c.startRecording(), isFalse);
    expect(c.state, VoiceState.idle);
  });

  test('playback ends by itself; clear deletes the file', () {
    fakeAsync((async) {
      final svc = FakeVoiceService();
      final c = VoiceController(svc);
      c.play(); // нет послания — ничего не происходит
      async.flushMicrotasks();
      expect(svc.plays, 0);

      c.startRecording();
      async.flushMicrotasks();
      async.elapse(const Duration(seconds: 5));
      c.stopRecording();
      async.flushMicrotasks();
      c.play();
      async.flushMicrotasks();
      expect(c.state, VoiceState.playing);
      svc.finish();
      async.flushMicrotasks();
      expect(c.state, VoiceState.idle);

      c.clear();
      async.flushMicrotasks();
      expect(c.message, isNull);
      expect(svc.hasFile, isFalse);
    });
  });

  test('clock format', () {
    expect(formatClock(5), '0:05');
    expect(formatClock(75), '1:15');
  });
}
