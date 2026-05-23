// написать самим
// переключение темной темы сделать
// иконку шистеренку на home page поставить и при нажатии попадать на setting page
// поле для отзыва. при отправки отзыва будет отправляться отзыву разработчика
// убрать или разрешить доступ на скриншот внутри прилоджения

import 'package:flutter/material.dart';
import '../components/myGradient.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Настройки",
          style: TextStyle(color: Colors.black87),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        flexibleSpace: Container(
          decoration: const BoxDecoration(gradient: myGradient),
        ),
      ),
      backgroundColor: Colors.white,
      body: const Center(
        child: Text(
          'Здесь будут настройки',
          style: TextStyle(color: Colors.grey, fontSize: 16),
        ),
      ),
    );
  }
}