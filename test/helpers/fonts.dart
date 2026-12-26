// Подгружает в тесты реальные шрифты (Arial) и иконки Cupertino вместо Ahem:
// у Ahem каждый символ шириной в кегль, и тесты вёрстки ловят то, чего нет
// на устройстве. Нужен macOS; на других системах ничего не делает.
import 'dart:io';

import 'package:flutter/services.dart';

Future<void> loadTestFonts() async {
  const base = '/System/Library/Fonts/Supplemental';
  if (!File('$base/Arial.ttf').existsSync()) return; // не macOS: остаётся Ahem
  Future<ByteData> bytes(String f) async =>
      ByteData.sublistView(await File('$base/$f').readAsBytes());
  final regular = await bytes('Arial.ttf');
  final bold = await bytes('Arial Bold.ttf');
  // Иконки Cupertino (в тестах шрифты пакетов сами не подгружаются).
  final icons = ByteData.sublistView(
    await File(
      '/Users/nursultan/.pub-cache/hosted/pub.dev/cupertino_icons-1.0.9/assets/CupertinoIcons.ttf',
    ).readAsBytes(),
  );
  await (FontLoader(
    'packages/cupertino_icons/CupertinoIcons',
  )..addFont(Future.value(icons))).load();
  for (final family in [
    'Ahem', // шрифт по умолчанию в тестах, если у стиля не задано семейство
    'Roboto',
    '.SF Pro Text',
    '.SF Pro Display',
    '.SF UI Text',
    '.SF UI Display',
    'CupertinoSystemText',
    'CupertinoSystemDisplay',
  ]) {
    final l = FontLoader(family)
      ..addFont(Future.value(regular))
      ..addFont(Future.value(bold));
    await l.load();
  }
}
