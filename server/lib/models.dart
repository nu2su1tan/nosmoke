// Модели того, что лежит в базе. Формат JSON тот же, что был раньше,
// поэтому старый data.json читается без конвертации.

class User {
  User({
    required this.id,
    required this.token,
    required this.nick,
    this.createdAt,
  });

  final String id;
  final String token;
  final String nick;
  final String? createdAt;

  factory User.fromJson(Map j) => User(
    id: j['id'] as String,
    token: j['token'] as String,
    nick: j['nick'] as String,
    createdAt: j['createdAt'] as String?,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'token': token,
    'nick': nick,
    'createdAt': createdAt,
  };
}

class Post {
  Post({
    required this.id,
    required this.userId,
    required this.nick,
    required this.text,
    required this.at,
    List<String>? likes,
    List<String>? reports,
    this.hidden = false,
  }) : likes = likes ?? [],
       reports = reports ?? [];

  final String id;
  final String userId;
  final String nick;
  final String text;
  final String at;
  final List<String> likes;
  final List<String> reports;
  bool hidden;

  factory Post.fromJson(Map j) => Post(
    id: j['id'] as String,
    userId: j['userId'] as String,
    nick: j['nick'] as String,
    text: j['text'] as String,
    at: j['at'] as String,
    likes: List<String>.from(j['likes'] as List? ?? []),
    reports: List<String>.from(j['reports'] as List? ?? []),
    hidden: j['hidden'] == true,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'userId': userId,
    'nick': nick,
    'text': text,
    'at': at,
    'likes': likes,
    'reports': reports,
    'hidden': hidden,
  };
}

class Comment {
  Comment({
    required this.id,
    required this.userId,
    required this.nick,
    required this.text,
    required this.at,
  });

  final String id;
  final String userId;
  final String nick;
  final String text;
  final String at;

  factory Comment.fromJson(Map j) => Comment(
    id: j['id'] as String,
    userId: j['userId'] as String,
    nick: j['nick'] as String,
    text: j['text'] as String,
    at: j['at'] as String,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'userId': userId,
    'nick': nick,
    'text': text,
    'at': at,
  };
}

class Invite {
  Invite({required this.ownerId, required this.createdAt, this.used = false});

  final String ownerId;
  final String createdAt;
  bool used;

  factory Invite.fromJson(Map j) => Invite(
    ownerId: j['ownerId'] as String,
    createdAt: j['createdAt'] as String,
    used: j['used'] == true,
  );

  Map<String, dynamic> toJson() => {
    'ownerId': ownerId,
    'createdAt': createdAt,
    'used': used,
  };
}

class Link {
  Link({required this.ownerId, required this.supporterId, required this.at});

  final String ownerId;
  final String supporterId;
  final String at;

  String get key => keyFor(ownerId, supporterId);
  static String keyFor(String owner, String supporter) => '$owner|$supporter';

  factory Link.fromJson(Map j) => Link(
    ownerId: j['ownerId'] as String,
    supporterId: j['supporterId'] as String,
    at: j['at'] as String,
  );

  Map<String, dynamic> toJson() => {
    'ownerId': ownerId,
    'supporterId': supporterId,
    'at': at,
  };
}

class Progress {
  Progress({
    this.smokeFreeDays = 0,
    this.daysInProgram = 0,
    this.cigsAvoided = 0,
    required this.updatedAt,
    this.lastSosAt,
  });

  final int smokeFreeDays;
  final int daysInProgram;
  final int cigsAvoided;
  final String updatedAt;
  String? lastSosAt;

  factory Progress.fromJson(Map j) => Progress(
    smokeFreeDays: j['smokeFreeDays'] as int? ?? 0,
    daysInProgram: j['daysInProgram'] as int? ?? 0,
    cigsAvoided: j['cigsAvoided'] as int? ?? 0,
    updatedAt: j['updatedAt'] as String,
    lastSosAt: j['lastSosAt'] as String?,
  );

  Map<String, dynamic> toJson() => {
    'smokeFreeDays': smokeFreeDays,
    'daysInProgram': daysInProgram,
    'cigsAvoided': cigsAvoided,
    'updatedAt': updatedAt,
    'lastSosAt': lastSosAt,
  };
}

class Message {
  Message({
    required this.id,
    required this.ownerId,
    required this.fromId,
    required this.nick,
    required this.text,
    required this.at,
  });

  final String id;
  final String ownerId;
  final String fromId;
  final String nick;
  final String text;
  final String at;

  factory Message.fromJson(Map j) => Message(
    id: j['id'] as String,
    ownerId: j['ownerId'] as String,
    fromId: j['fromId'] as String,
    nick: j['nick'] as String,
    text: j['text'] as String,
    at: j['at'] as String,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'ownerId': ownerId,
    'fromId': fromId,
    'nick': nick,
    'text': text,
    'at': at,
  };
}
