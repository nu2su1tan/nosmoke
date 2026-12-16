import 'package:flutter_test/flutter_test.dart';
import 'package:nosmoke/core/network/api_client.dart';
import 'package:nosmoke/features/coach/data/coach_service.dart';
import 'package:nosmoke/features/coach/domain/coach.dart';
import 'package:nosmoke/features/coach/presentation/coach_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Coach implements CoachService {
  int calls = 0;
  bool fail = false;
  bool freeLimit = false;

  @override
  Future<String> reply(List<CoachMessage> history, String context) async {
    calls++;
    if (fail) throw Exception('down');
    if (freeLimit) throw const ApiException(402, 'free_limit');
    return 'ok ${history.length}';
  }
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  late _Coach coach;
  late DateTime now;
  CoachController make({bool online = true, bool unlimited = false}) =>
      CoachController(
        remote: () => online ? coach : null,
        context: () => 'ctx',
        unlimited: () => unlimited,
        clock: () => now,
      );

  setUp(() {
    coach = _Coach();
    now = DateTime(2026, 12, 8, 10);
  });

  test('asks for consent first, then answers', () async {
    final c = make();
    await c.load();
    expect(await c.send('тянет'), CoachSend.needsConsent);
    expect(c.messages, isEmpty);
    await c.allow();
    expect(await c.send('тянет'), CoachSend.sent);
    expect(c.messages.map((m) => m.text), ['тянет', 'ok 1']);
  });

  test('three free answers a day, then the limit; a new day resets', () async {
    final c = make();
    await c.load();
    await c.allow();
    for (var i = 0; i < freeCoachPerDay; i++) {
      expect(await c.send('q$i'), CoachSend.sent);
    }
    expect(c.freeLeft, 0);
    expect(await c.send('more'), CoachSend.limit);

    final again = make();
    await again.load();
    expect(again.freeLeft, 0, reason: 'usage is stored');
    now = DateTime(2026, 12, 9, 8);
    expect(again.freeLeft, freeCoachPerDay);
  });

  test('a failed reply is not counted and is not sent back', () async {
    final c = make();
    await c.load();
    await c.allow();
    coach.fail = true;
    await c.send('a');
    expect(c.messages.last.error, isTrue);
    expect(c.freeLeft, freeCoachPerDay);
    coach.fail = false;
    await c.send('b');
    expect(c.messages.last.text, 'ok 3');
  });

  test('402 from the server opens the paywall for a free user', () async {
    final c = make();
    await c.load();
    await c.allow();
    coach.freeLimit = true;
    expect(await c.send('a'), CoachSend.limit);
    expect(c.messages, isEmpty);
    expect(c.sending, isFalse);
  });

  test('402 for someone already unlimited is a plain error, no loop', () async {
    final c = make(unlimited: true);
    await c.load();
    await c.allow();
    coach.freeLimit = true;
    expect(await c.send('a'), CoachSend.sent);
    expect(c.messages.last.error, isTrue);
  });

  test('NoSmoke+ has no limit; offline has no server', () async {
    final c = make(unlimited: true);
    expect(c.freeLeft, isNull);
    expect(await make(online: false).send('x'), CoachSend.offline);
  });

  test(
    'a crisis message gets a local answer: no consent, server or limit',
    () async {
      final c = make(online: false);
      expect(await c.send('Я не хочу жить'), CoachSend.sent);
      expect(c.messages.last.text, contains('экстренную службу'));
      expect(isCrisisMessage('I want to kill myself'), isTrue);
      expect(isCrisisMessage('Өмір сүргім келмейді'), isTrue);
      expect(isCrisisMessage('Хочу курить'), isFalse);
      expect(coach.calls, 0);
    },
  );

  test('coach is hidden where the Gemini free tier is not allowed', () {
    expect(coachAvailableIn('KZ'), isTrue);
    expect(coachAvailableIn('kg'), isTrue);
    expect(coachAvailableIn(null), isTrue);
    for (final c in ['DE', 'FR', 'GB', 'CH', 'NO', 'RU']) {
      expect(coachAvailableIn(c), isFalse, reason: c);
    }
  });
}
