import 'dart:io';

import 'package:nosmoke_server/app.dart';
import 'package:nosmoke_server/coach_backend.dart';
import 'package:nosmoke_server/db.dart';
import 'package:shelf/shelf_io.dart' as io;

/// Запуск: ANTHROPIC_API_KEY=... PORT=8080 DATA_FILE=data.json dart run bin/server.dart
Future<void> main() async {
  final env = Platform.environment;
  final key = env['ANTHROPIC_API_KEY'];
  final geminiKey = env['GEMINI_API_KEY'];
  final CoachBackend? backend = key != null && key.isNotEmpty
      ? AnthropicCoachBackend(apiKey: key)
      : geminiKey != null && geminiKey.isNotEmpty
      ? GeminiCoachBackend(
          apiKey: geminiKey,
          models: _models(env['GEMINI_MODEL']) ?? geminiModels,
        )
      : null;
  final handler = buildHandler(Db.load(env['DATA_FILE']), coach: backend);
  final server = await io.serve(
    handler,
    InternetAddress.anyIPv4,
    int.tryParse(env['PORT'] ?? '') ?? 8080,
  );
  stdout.writeln(
    'NoSmoke server: http://${server.address.host}:${server.port} '
    '(коуч: ${backend == null ? 'выключен, нет GEMINI_API_KEY/ANTHROPIC_API_KEY' : backend.runtimeType})',
  );
}

/// GEMINI_MODEL может перечислять модели через запятую.
List<String>? _models(String? raw) {
  final list = [
    for (final m in (raw ?? '').split(','))
      if (m.trim().isNotEmpty) m.trim(),
  ];
  return list.isEmpty ? null : list;
}
