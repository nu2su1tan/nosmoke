import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nosmoke/features/appearance/data/app_icon_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('every icon choice has a preview in the assets', () async {
    for (final i in AppIconChoice.values) {
      final data = await rootBundle.load('assets/icons/${i.name}.png');
      expect(data.lengthInBytes, greaterThan(1000), reason: i.name);
    }
  });
}
