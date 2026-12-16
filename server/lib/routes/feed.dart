import 'package:shelf_router/shelf_router.dart';
import 'package:shelf/shelf.dart';

import '../db.dart';
import '../moderation.dart';
import 'common.dart';

void feedRoutes(Router r, Ctx c) {
  final db = c.db;

  Map<String, dynamic> postJson(Post p, String me) => {
    'id': p.id,
    'nick': p.nick,
    'text': p.text,
    'at': p.at,
    'likes': p.likes.length,
    'liked': p.likes.contains(me),
    'comments': (db.comments[p.id] ?? []).length,
    'mine': p.userId == me,
  };

  Post findPost(String id) {
    final p = db.posts[id];
    if (p == null || p.hidden) throw HttpError(404, 'not_found');
    return p;
  }

  r.get('/posts', (Request req) {
    final me = c.auth(req).id;
    final n = int.tryParse(req.url.queryParameters['limit'] ?? '') ?? 30;
    final visible = db.posts.values.where((p) => !p.hidden).toList()
      ..sort((a, b) => b.at.compareTo(a.at));
    return jsonRes({
      'posts': [for (final p in visible.take(n.clamp(1, 100))) postJson(p, me)],
    });
  });

  r.post('/posts', (Request req) async {
    final u = c.auth(req);
    final text = str(await c.body(req), 'text');
    final m = moderate(text);
    if (!m.isOk) throw HttpError(422, m.error!);
    c.limit('post:${u.id}', 10, const Duration(hours: 1));
    final post = Post(
      id: randomId(c.rnd),
      userId: u.id,
      nick: u.nick,
      text: text!.trim(),
      at: c.now(),
    );
    db.putPost(post);
    db.save();
    return jsonRes(postJson(post, u.id), 201);
  });

  r.delete('/posts/<id>', (Request req, String id) {
    final u = c.auth(req);
    final p = findPost(id);
    if (p.userId != u.id) throw HttpError(403, 'forbidden');
    db.deletePost(id);
    db.save();
    return jsonRes({'ok': true});
  });

  r.post('/posts/<id>/like', (Request req, String id) {
    final me = c.auth(req).id;
    final p = findPost(id);
    final liked = !p.likes.contains(me);
    liked ? p.likes.add(me) : p.likes.remove(me);
    db.putPost(p);
    db.save();
    return jsonRes({'likes': p.likes.length, 'liked': liked});
  });

  r.post('/posts/<id>/report', (Request req, String id) {
    final me = c.auth(req).id;
    final p = findPost(id);
    if (!p.reports.contains(me)) p.reports.add(me);
    if (p.reports.length >= reportsToHide) p.hidden = true;
    db.putPost(p);
    db.save();
    return jsonRes({'ok': true});
  });

  r.get('/posts/<id>/comments', (Request req, String id) {
    final me = c.auth(req).id;
    findPost(id);
    return jsonRes({
      'comments': [
        for (final x in db.comments[id] ?? <Comment>[])
          {
            'id': x.id,
            'nick': x.nick,
            'text': x.text,
            'at': x.at,
            'mine': x.userId == me,
          },
      ],
    });
  });

  r.post('/posts/<id>/comments', (Request req, String id) async {
    final u = c.auth(req);
    findPost(id);
    final text = str(await c.body(req), 'text');
    final m = moderate(text, maxLength: maxCommentLength);
    if (!m.isOk) throw HttpError(422, m.error!);
    c.limit('comment:${u.id}', 30, const Duration(hours: 1));
    final x = Comment(
      id: randomId(c.rnd),
      userId: u.id,
      nick: u.nick,
      text: text!.trim(),
      at: c.now(),
    );
    db.putComments(id, [...?db.comments[id], x]);
    db.save();
    return jsonRes({
      'id': x.id,
      'nick': x.nick,
      'text': x.text,
      'at': x.at,
      'mine': true,
    }, 201);
  });
}
