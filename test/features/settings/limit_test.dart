import 'package:flutter_test/flutter_test.dart';
import 'package:nosmoke/features/settings/data/settings_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('custom daily limit is saved, loaded and cleared', () async {
    final store = SettingsStore();
    expect(await store.loadDailyLimit(), isNull);
    await store.saveDailyLimit(7);
    expect(await store.loadDailyLimit(), 7);
    await store.saveDailyLimit(null);
    expect(await store.loadDailyLimit(), isNull);
    await store.saveDailyLimit(4);
    await store.clear();
    expect(await store.loadDailyLimit(), isNull);
  });
}
