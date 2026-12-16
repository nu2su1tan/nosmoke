import 'dart:io' show stderr;

import 'package:shelf_router/shelf_router.dart';
import 'package:shelf/shelf.dart';

import '../coach_backend.dart';
import '../premium.dart';
import 'common.dart';

/// Лимиты на коуча. Счётчик в приложении — только для UI, настоящие здесь:
/// за каждый ответ платим мы, а /coach можно дёрнуть и curl-ом.
class CoachLimits {
  const CoachLimits({
    this.perUserHour = 40,
    this.perIpHour = 60,
    this.totalPerDay = 1000,
    this.freePerUserDay = 3,
    this.freePerIpDay = 15,
  });

  final int perUserHour;
  final int perIpHour;

  /// Общий потолок на весь сервер за сутки, последняя защита ключа.
  final int totalPerDay;

  // эти два работают только если подключена проверка подписки
  final int freePerUserDay;
  final int freePerIpDay;
}

void coachRoutes(
  Router r,
  Ctx c,
  CoachBackend? coach,
  PremiumChecker? premium,
  CoachLimits lim,
) {
  r.post('/coach', (Request req) async {
    final u = c.auth(req);
    if (coach == null) throw HttpError(503, 'coach_unavailable');
    final j = await c.body(req);
    final raw = j['messages'];
    final messages = sanitizeMessages(raw is List ? raw : const []);
    if (messages.isEmpty) throw HttpError(400, 'no_messages');

    const hour = Duration(hours: 1), day = Duration(days: 1);
    final ip = clientIp(req);
    c.limit('coach:${u.id}', lim.perUserHour, hour);
    c.limit('coach-ip:$ip', lim.perIpHour, hour);
    if (premium != null) {
      final paid = await premium.isPremium(req.headers['x-rc-user']);
      if (!paid) {
        c.limit(
          'coach-free:${u.id}',
          lim.freePerUserDay,
          day,
          status: 402,
          code: 'free_limit',
        );
        // новый аккаунт завести легко, поэтому считаем ещё и по IP
        c.limit(
          'coach-free-ip:$ip',
          lim.freePerIpDay,
          day,
          status: 402,
          code: 'free_limit',
        );
      }
    }
    // общий счётчик последним, чтобы отбитые запросы его не съедали
    c.limit('coach-total', lim.totalPerDay, day);

    var context = (str(j, 'context') ?? '').trim();
    if (context.length > 1500) context = context.substring(0, 1500);
    try {
      return jsonRes({'reply': await coach.reply(messages, context)});
    } on CoachUnavailable catch (e) {
      // Только причина, без текста сообщений.
      stderr.writeln('coach: ${e.reason}');
      throw HttpError(503, 'coach_unavailable');
    }
  });
}
