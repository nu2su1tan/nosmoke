import 'package:flutter/foundation.dart';
import 'package:share_plus/share_plus.dart';

abstract class ShareService {
  Future<void> shareText(String text);

  /// Картинка (PNG) с подписью, например карточка прогресса для сторис.
  Future<void> shareImage(Uint8List png, {String text = ''});
}

class SharePlusService implements ShareService {
  const SharePlusService();

  @override
  Future<void> shareText(String text) async {
    try {
      await SharePlus.instance.share(ShareParams(text: text));
    } catch (e) {
      debugPrint('Share failed: $e');
    }
  }

  @override
  Future<void> shareImage(Uint8List png, {String text = ''}) async {
    try {
      await SharePlus.instance.share(
        ShareParams(
          text: text.isEmpty ? null : text,
          files: [
            XFile.fromData(png, mimeType: 'image/png', name: 'nosmoke.png'),
          ],
        ),
      );
    } catch (e) {
      debugPrint('Share image failed: $e');
    }
  }
}
