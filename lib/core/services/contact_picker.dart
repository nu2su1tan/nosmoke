import 'package:flutter/foundation.dart';
import 'package:flutter_native_contact_picker/flutter_native_contact_picker.dart';

/// Контакт, выбранный в системной адресной книге.
class PickedContact {
  const PickedContact({required this.name, required this.phone});

  final String name;
  final String phone;
}

abstract class ContactPicker {
  /// Открывает системный выбор номера из контактов. null — человек закрыл
  /// окно или выбрать не удалось.
  Future<PickedContact?> pickPhone();
}

/// Системное окно контактов (iOS: CNContactPickerViewController, Android:
/// выбор телефона). Разрешение на доступ к контактам не нужно: приложение
/// получает только тот номер, который человек выбрал сам.
class NativeContactPicker implements ContactPicker {
  const NativeContactPicker();

  @override
  Future<PickedContact?> pickPhone() async {
    try {
      final c = await FlutterNativeContactPicker().selectPhoneNumber();
      final phone = c?.selectedPhoneNumber ?? c?.phoneNumbers?.firstOrNull;
      if (c == null || phone == null || phone.trim().isEmpty) return null;
      return PickedContact(name: c.fullName?.trim() ?? '', phone: phone);
    } catch (e) {
      debugPrint('Contact picker failed: $e');
      return null;
    }
  }
}
