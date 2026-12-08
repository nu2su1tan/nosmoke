import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:nosmoke_server/coach_backend.dart';
import 'package:test/test.dart';

void main() {
  geminiTests();
  late http.Request captured;

  AnthropicCoachBackend backend(
    Map<String, dynamic> response, {
    int status = 200,
  }) => AnthropicCoachBackend(
    apiKey: 'test-key',
    client: MockClient((req) async {
      captured = req;
      return http.Response.bytes(
        utf8.encode(jsonEncode(response)),
        status,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    }),
  );

  test('sends a well-formed Messages API request', () async {
    final b = backend({
      'stop_reason': 'end_turn',
      'content': [
        {'type': 'text', 'text': 'Подыши глубоко.'},
      ],
    });
    final reply = await b.reply([
      {'role': 'user', 'content': 'Тянет'},
    ], 'Без сигарет: 3 дня');

    expect(reply, 'Подыши глубоко.');
    expect(captured.url.toString(), 'https://api.anthropic.com/v1/messages');
    expect(captured.headers['x-api-key'], 'test-key');
    expect(captured.headers['anthropic-version'], '2026-10-21');

    final body = jsonDecode(captured.body) as Map<String, dynamic>;
    expect(body['model'], 'claude-opus-5-5');
    expect(body['max_tokens'], greaterThan(0));
    expect(body['messages'], [
      {'role': 'user', 'content': 'Тянет'},
    ]);
    expect(body['system'], contains('Без сигарет: 3 дня'));
    expect(body['system'], contains('Ты не врач'));
    expect(body['output_config'], {'effort': 'low'});
    expect(body['fallbacks'], 'default');
    expect(
      captured.headers['anthropic-beta'],
      'server-side-fallback-2026-07-01',
    );
    // Параметры, которые новые модели отклоняют (400), отправлять нельзя.
    for (final k in ['temperature', 'top_p', 'top_k', 'budget_tokens']) {
      expect(body.containsKey(k), isFalse, reason: k);
    }
    expect(body.containsKey('thinking'), isFalse);
  });

  test('joins several text blocks and ignores thinking blocks', () async {
    final b = backend({
      'content': [
        {'type': 'thinking', 'thinking': ''},
        {'type': 'text', 'text': 'Первое.'},
        {'type': 'text', 'text': 'Второе.'},
      ],
    });
    expect(
      await b.reply([
        {'role': 'user', 'content': 'x'},
      ], ''),
      'Первое.\nВторое.',
    );
  });

  test(
    'upstream error, refusal and empty reply become CoachUnavailable',
    () async {
      for (final (resp, status) in [
        (<String, dynamic>{'error': {}}, 500),
        (<String, dynamic>{'error': {}}, 429),
        (<String, dynamic>{'stop_reason': 'refusal', 'content': []}, 200),
        (<String, dynamic>{'content': []}, 200),
      ]) {
        final b = backend(resp, status: status);
        expect(
          () => b.reply([
            {'role': 'user', 'content': 'x'},
          ], ''),
          throwsA(isA<CoachUnavailable>()),
          reason: '$status $resp',
        );
      }
    },
  );

  test('system prompt keeps the safety rules', () {
    expect(coachSystemPrompt, contains('не врач'));
    expect(coachSystemPrompt, contains('экстренную службу'));
    expect(coachSystemPrompt, contains('Срыв — не провал'));
  });
}

void geminiTests() {
  test('Gemini safety blocks become CoachUnavailable', () async {
    for (final reply in [
      {
        'promptFeedback': {'blockReason': 'SAFETY'},
      },
      {
        'candidates': [
          {
            'finishReason': 'SAFETY',
            'content': {
              'parts': [
                {'text': 'частично'},
              ],
            },
          },
        ],
      },
    ]) {
      final b = GeminiCoachBackend(
        apiKey: 'k',
        client: MockClient(
          (_) async => http.Response.bytes(utf8.encode(jsonEncode(reply)), 200),
        ),
      );
      await expectLater(
        b.reply([
          {'role': 'user', 'content': 'x'},
        ], 'ctx'),
        throwsA(isA<CoachUnavailable>()),
      );
    }
  });

  test('Gemini backend maps roles and parses reply', () async {
    late http.Request req;
    final b = GeminiCoachBackend(
      apiKey: 'k',
      client: MockClient((r) async {
        req = r;
        return http.Response.bytes(
          utf8.encode(
            jsonEncode({
              'candidates': [
                {
                  'content': {
                    'parts': [
                      {'text': 'Держись.'},
                    ],
                  },
                },
              ],
            }),
          ),
          200,
        );
      }),
    );
    final out = await b.reply([
      {'role': 'user', 'content': 'Тянет'},
      {'role': 'assistant', 'content': 'Дыши'},
      {'role': 'user', 'content': 'Ещё'},
    ], 'ctx');
    expect(out, 'Держись.');
    expect(req.headers['x-goog-api-key'], 'k');
    final body = jsonDecode(req.body) as Map<String, dynamic>;
    expect((body['contents'] as List).map((c) => c['role']), [
      'user',
      'model',
      'user',
    ]);
    expect(jsonEncode(body['systemInstruction']), contains('ctx'));
  });
}
