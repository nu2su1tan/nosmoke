import 'package:shelf_router/shelf_router.dart';
import 'package:shelf/shelf.dart';

import '../db.dart';
import 'common.dart';

void accountRoutes(Router r, Ctx c) {
  final db = c.db;

  r.post('/register', (Request req) {
    c.limit('register:${clientIp(req)}', 20, const Duration(hours: 1));
    final u = User(
      id: randomId(c.rnd),
      token: randomToken(c.rnd),
      nick: randomNick(c.rnd),
      createdAt: c.now(),
    );
    db.putUser(u);
    db.save();
    return jsonRes({'userId': u.id, 'token': u.token, 'nick': u.nick});
  });

  /// Полное удаление данных пользователя: учётка, посты, комментарии,
  /// связи, сводка прогресса и сообщения.
  r.delete('/account', (Request req) {
    final me = c.auth(req).id;
    for (final p in db.posts.values.toList()) {
      if (p.userId == me) {
        db.deletePost(p.id);
      } else if (p.likes.contains(me) || p.reports.contains(me)) {
        p.likes.remove(me);
        p.reports.remove(me);
        db.putPost(p);
      }
    }
    for (final e in db.comments.entries.toList()) {
      final left = e.value.where((x) => x.userId != me).toList();
      if (left.length != e.value.length) db.putComments(e.key, left);
    }
    db.links.values
        .where((l) => l.ownerId == me || l.supporterId == me)
        .map((l) => l.key)
        .toList()
        .forEach(db.deleteLink);
    db.invites.entries
        .where((e) => e.value.ownerId == me)
        .map((e) => e.key)
        .toList()
        .forEach(db.deleteInvite);
    db.deleteProgress(me);
    // И полученные, и отправленные ободрения (в них псевдоним человека).
    db.messages.values
        .where((m) => m.ownerId == me || m.fromId == me)
        .map((m) => m.id)
        .toList()
        .forEach(db.deleteMessage);
    db.deleteUser(me);
    db.save();
    return jsonRes({'ok': true});
  });
}
