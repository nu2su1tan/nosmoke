import 'package:shelf_router/shelf_router.dart';
import 'package:shelf/shelf.dart';

import '../db.dart';
import '../moderation.dart';
import 'common.dart';

void supporterRoutes(Router r, Ctx c) {
  final db = c.db;
  bool linked(String owner, String supporter) =>
      db.links.containsKey(Link.keyFor(owner, supporter));

  r.post('/invites', (Request req) {
    final u = c.auth(req);
    c.limit('invite:${u.id}', 10, const Duration(hours: 1));
    final code = randomInviteCode(c.rnd);
    db.putInvite(code, Invite(ownerId: u.id, createdAt: c.now()));
    db.save();
    return jsonRes({'code': code, 'expiresInDays': 7}, 201);
  });

  r.post('/invites/accept', (Request req) async {
    final u = c.auth(req);
    final j = await c.body(req);
    c.limit('accept:${u.id}', 10, const Duration(hours: 1));
    final code = (str(j, 'code') ?? '').trim().toUpperCase();
    final inv = db.invites[code];
    if (inv == null || inv.used) throw HttpError(404, 'invalid_code');
    final created = DateTime.parse(inv.createdAt);
    if (c.clock().difference(created) > const Duration(days: 7)) {
      throw HttpError(410, 'expired');
    }
    final ownerId = inv.ownerId;
    if (ownerId == u.id) throw HttpError(400, 'own_code');
    if (linked(ownerId, u.id)) throw HttpError(409, 'already_linked');
    if (db.links.values.where((l) => l.ownerId == ownerId).length >= 5) {
      throw HttpError(409, 'too_many_supporters');
    }
    db.putInvite(code, inv..used = true);
    db.putLink(Link(ownerId: ownerId, supporterId: u.id, at: c.now()));
    db.save();
    return jsonRes({'ownerNick': db.users[ownerId]!.nick});
  });

  r.put('/progress', (Request req) async {
    final u = c.auth(req);
    final j = await c.body(req);
    int n(String k) {
      final v = j[k];
      if (v is int && v >= 0 && v < 100000) return v;
      throw HttpError(400, 'bad_$k');
    }

    final p = Progress(
      smokeFreeDays: n('smokeFreeDays'),
      daysInProgram: n('daysInProgram'),
      cigsAvoided: n('cigsAvoided'),
      updatedAt: c.now(),
      lastSosAt: db.progress[u.id]?.lastSosAt,
    );
    db.putProgress(u.id, p);
    db.save();
    return jsonRes({'ok': true});
  });

  r.post('/sos', (Request req) {
    final u = c.auth(req);
    final p = db.progress[u.id] ?? Progress(updatedAt: c.now());
    db.putProgress(u.id, p..lastSosAt = c.now());
    db.save();
    return jsonRes({'ok': true});
  });

  r.get('/supporting', (Request req) {
    final me = c.auth(req).id;
    final owners = [];
    for (final l in db.links.values.where((l) => l.supporterId == me)) {
      final p = db.progress[l.ownerId];
      owners.add({
        'ownerId': l.ownerId,
        'nick': db.users[l.ownerId]?.nick,
        'smokeFreeDays': p?.smokeFreeDays ?? 0,
        'daysInProgram': p?.daysInProgram ?? 0,
        'updatedAt': p?.updatedAt,
        'lastSosAt': p?.lastSosAt,
      });
    }
    return jsonRes({'owners': owners});
  });

  r.get('/supporters', (Request req) {
    final me = c.auth(req).id;
    return jsonRes({
      'supporters': [
        for (final l in db.links.values.where((l) => l.ownerId == me))
          {
            'supporterId': l.supporterId,
            'nick': db.users[l.supporterId]?.nick,
            'since': l.at,
          },
      ],
    });
  });

  r.post('/cheers', (Request req) async {
    final u = c.auth(req);
    final j = await c.body(req);
    final ownerId = str(j, 'ownerId') ?? '';
    if (!linked(ownerId, u.id)) throw HttpError(403, 'not_linked');
    final text = str(j, 'text');
    final m = moderate(text, maxLength: maxCheerLength);
    if (!m.isOk) throw HttpError(422, m.error!);
    c.limit('cheer:${u.id}', 20, const Duration(days: 1));
    db.putMessage(
      Message(
        id: randomId(c.rnd),
        ownerId: ownerId,
        fromId: u.id,
        nick: u.nick,
        text: text!.trim(),
        at: c.now(),
      ),
    );
    db.save();
    return jsonRes({'ok': true}, 201);
  });

  r.get('/messages', (Request req) {
    final me = c.auth(req).id;
    final since = req.url.queryParameters['since'];
    final mine =
        db.messages.values
            .where((m) => m.ownerId == me)
            .where((m) => since == null || m.at.compareTo(since) > 0)
            .toList()
          ..sort((a, b) => b.at.compareTo(a.at));
    return jsonRes({
      'messages': [
        for (final m in mine.take(50))
          {'id': m.id, 'nick': m.nick, 'text': m.text, 'at': m.at},
      ],
    });
  });

  r.delete('/links/<otherId>', (Request req, String otherId) {
    final me = c.auth(req).id;
    final keys = [
      Link.keyFor(me, otherId),
      Link.keyFor(otherId, me),
    ].where(db.links.containsKey).toList();
    if (keys.isEmpty) throw HttpError(404, 'not_found');
    keys.forEach(db.deleteLink);
    db.save();
    return jsonRes({'ok': true});
  });
}
