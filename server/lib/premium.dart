import 'dart:convert';

import 'package:http/http.dart' as http;

abstract class PremiumChecker {
  Future<bool> isPremium(String? appUserId);
}

/// Спрашивает у RevenueCat, есть ли у человека активная подписка.
class RevenueCatChecker implements PremiumChecker {
  RevenueCatChecker(
    this.secretKey, {
    this.entitlement = 'premium',
    http.Client? client,
    DateTime Function()? now,
  }) : _client = client ?? http.Client(),
       _now = now ?? DateTime.now;

  final String secretKey;
  final String entitlement;
  final http.Client _client;
  final DateTime Function() _now;

  final Map<String, (bool, DateTime)> _cache = {};

  @override
  Future<bool> isPremium(String? appUserId) async {
    if (appUserId == null || appUserId.isEmpty || appUserId.length > 200) {
      return false;
    }
    final now = _now();
    final hit = _cache[appUserId];
    if (hit != null && now.difference(hit.$2) < const Duration(minutes: 10)) {
      return hit.$1;
    }
    try {
      final res = await _client
          .get(
            Uri.https(
              'api.revenuecat.com',
              '/',
            ).replace(pathSegments: ['v1', 'subscribers', appUserId]),
            headers: {'authorization': 'Bearer $secretKey'},
          )
          .timeout(const Duration(seconds: 4));
      if (res.statusCode != 200 && res.statusCode != 201) return false;
      final j = jsonDecode(res.body) as Map;
      final e =
          ((j['subscriber'] as Map?)?['entitlements'] as Map?)?[entitlement];
      var active = false;
      if (e is Map) {
        final exp = e['expires_date'];
        active = exp == null || DateTime.parse(exp as String).isAfter(now);
      }
      if (_cache.length > 10000) _cache.clear();
      _cache[appUserId] = (active, now);
      return active;
    } catch (_) {
      // RevenueCat лежит: берём прошлый ответ, если он был
      return hit?.$1 ?? false;
    }
  }
}
