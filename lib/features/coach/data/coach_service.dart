import '../../../core/network/api_client.dart';
import '../domain/coach.dart';

abstract class CoachService {
  Future<String> reply(List<CoachMessage> history, String context);
}

/// Коуч на сервере NoSmoke: ключ модели хранится на сервере, не в приложении.
class RemoteCoach implements CoachService {
  RemoteCoach(this._api, {this.purchaseUserId});

  final ApiClient _api;

  /// id покупателя в RevenueCat: по нему сервер проверяет подписку.
  final Future<String?> Function()? purchaseUserId;

  // сервер ждёт модель до 45 секунд, поэтому мы ждём чуть дольше него.
  // иначе ответ приходит (и оплачивается), когда его уже никто не слушает
  static const timeout = Duration(seconds: 55);

  @override
  Future<String> reply(List<CoachMessage> history, String context) async {
    final rcId = await purchaseUserId?.call();
    final j = await _api.post(
      '/coach',
      {
        'messages': [
          for (final m in history)
            if (!m.error)
              {
                'role': m.role == CoachRole.user ? 'user' : 'assistant',
                'text': m.text,
              },
        ],
        'context': context,
      },
      timeout,
      {'x-rc-user': ?rcId},
    );
    final text = (j['reply'] as String?)?.trim() ?? '';
    if (text.isEmpty) throw const ApiException(502, 'empty_reply');
    return text;
  }
}
