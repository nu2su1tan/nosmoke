import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Альтернативные иконки приложения (iOS). Имена совпадают с наборами
/// AppIcon-* в ios/Runner/Assets.xcassets.
enum AppIconChoice {
  classic(null),
  graphite('AppIcon-Graphite'),
  ocean('AppIcon-Ocean'),
  violet('AppIcon-Violet');

  const AppIconChoice(this.iosName);

  /// null — основная иконка.
  final String? iosName;
}

abstract class AppIconService {
  bool get supported;

  /// true — иконка сменилась.
  Future<bool> set(AppIconChoice icon);
}

class PlatformAppIconService implements AppIconService {
  const PlatformAppIconService();

  static const _channel = MethodChannel('nosmoke/app_icon');

  @override
  bool get supported => !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;

  @override
  Future<bool> set(AppIconChoice icon) async {
    if (!supported) return false;
    try {
      return await _channel.invokeMethod<bool>('set', icon.iosName) ?? false;
    } catch (e) {
      debugPrint('App icon change failed: $e');
      return false;
    }
  }
}
