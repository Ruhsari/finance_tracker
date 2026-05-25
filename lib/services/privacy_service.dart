import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class PrivacyService {
  static const MethodChannel _channel = MethodChannel('privacy_channel');

  static Future<void> setScreenshotProtection(bool enabled) async {
    try {
      // 1. Вызов нативного метода (теперь имя 'enabled' совпадает с Kotlin)
      await _channel.invokeMethod('setScreenshotProtection', {'enabled': enabled});

      // 2. Сохранение в защищенное хранилище
      await saveScreenshotProtection(enabled);
    } catch (e) {
      print("Ошибка при установке защиты: $e");
    }
  }

  static Future<bool> loadScreenshotProtection() async {
    final result = await const FlutterSecureStorage().read(key: "screen_protection");
    return result == "true";
  }

  static Future<void> saveScreenshotProtection(bool value) async {
    await const FlutterSecureStorage().write(
      key: "screen_protection",
      value: value.toString(),
    );
  }
}