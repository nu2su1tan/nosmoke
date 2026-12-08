import '../../../core/network/api_client.dart';
import '../domain/coach.dart';

abstract class CoachService {
  Future<String> reply(List<CoachMessage> history, String context);
}

/// Коуч на сервере NoSmoke: ключ модели хранится на сервере, не в приложении.
class RemoteCoach implements CoachService {
  RemoteCoach(this._api);

  final ApiClient _api;

  @override
  Future<String> reply(List<CoachMessage> history, String context) async {
    final j = await _api.post('/coach', {
      'messages': [
        for (final m in history)
          if (!m.error)
            {
              'role': m.role == CoachRole.user ? 'user' : 'assistant',
              'text': m.text,
            },
      ],
      'context': context,
    });
    final text = (j['reply'] as String?)?.trim() ?? '';
    if (text.isEmpty) throw const ApiException(502, 'empty_reply');
    return text;
  }
}
