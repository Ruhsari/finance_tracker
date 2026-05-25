import 'package:flutter/material.dart';
import '../services/settings_service.dart'; // Предполагаю, у тебя там метод для сохранения

class ThemeService {

  static final ValueNotifier<ThemeMode> themeNotifier = ValueNotifier(

    ThemeMode.light,

  );

  static void setTheme(bool isDark) {

    themeNotifier.value = isDark ? ThemeMode.dark : ThemeMode.light;

  }

}

