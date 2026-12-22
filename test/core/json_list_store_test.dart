import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:nosmoke/core/storage/json_list_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

JsonListStore<int> _store() => JsonListStore<int>(
  key: 'numbers_v1',
  fromJson: (j) => j['n'] as int,
  toJson: (n) => {'n': n},
);

void main() {
  test('broken JSON is kept in a backup instead of being lost', () async {
    SharedPreferences.setMockInitialValues({'numbers_v1': '{not json'});
    final store = _store();

    expect(await store.load(), isEmpty);
    await store.save([1]); // следующее сохранение перезаписывает ключ

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('numbers_v1_corrupted'), '{not json');
  });

  test('a bad record is skipped and the original is kept in a backup', () async {
    final raw = jsonEncode([
      {'n': 1},
      'not a map',
      {'n': 3},
    ]);
    SharedPreferences.setMockInitialValues({'numbers_v1': raw});
    final store = _store();

    expect(await store.load(), [1, 3]);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('numbers_v1_corrupted'), raw);
  });

  test('clean data makes no backup, and clear removes backup too', () async {
    SharedPreferences.setMockInitialValues({
      'numbers_v1': jsonEncode([
        {'n': 7},
      ]),
      'numbers_v1_corrupted': 'old',
    });
    final store = _store();
    final prefs = await SharedPreferences.getInstance();

    expect(await store.load(), [7]);
    await store.clear();
    expect(prefs.getString('numbers_v1'), isNull);
    expect(prefs.getString('numbers_v1_corrupted'), isNull);
  });
}
