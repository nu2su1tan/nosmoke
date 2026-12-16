import 'dart:math';

import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import 'coach_backend.dart';
import 'db.dart';
import 'premium.dart';
import 'routes/account.dart';
import 'routes/coach.dart';
import 'routes/common.dart';
import 'routes/feed.dart';
import 'routes/supporters.dart';

export 'routes/coach.dart' show CoachLimits;

/// Собирает все маршруты. [now] и [random] подменяются в тестах.
Handler buildHandler(
  Db db, {
  CoachBackend? coach,
  PremiumChecker? premium,
  CoachLimits coachLimits = const CoachLimits(),
  DateTime Function()? now,
  Random? random,
}) {
  final ctx = Ctx(db, now ?? DateTime.now, random ?? Random.secure());
  final r = Router();

  r.get('/health', (Request req) => jsonRes({'ok': true}));
  accountRoutes(r, ctx);
  feedRoutes(r, ctx);
  supporterRoutes(r, ctx);
  coachRoutes(r, ctx, coach, premium, coachLimits);

  return const Pipeline().addMiddleware(_errors()).addHandler(r.call);
}

Middleware _errors() =>
    (inner) => (req) async {
      try {
        return await inner(req);
      } on HttpError catch (e) {
        return jsonRes({'error': e.code}, e.status);
      } catch (_) {
        return jsonRes({'error': 'internal'}, 500);
      }
    };
