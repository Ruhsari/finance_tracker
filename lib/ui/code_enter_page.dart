import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../auth/enter_cubit/enter_auth_cubit.dart';
import '../auth/enter_state/enter_auth_state.dart';
import '../components/myGradient.dart';
import '../session/app_session_cubit.dart';

class CodeEnterPage extends StatelessWidget { // Исправил опечатку в названии класса
  const CodeEnterPage({super.key});

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        body: BlocConsumer<EnterAuthCubit, EnterAuthState>(
          listener: (context, state) {
            if (state.isSuccess) {
              // Разблокируем сессию
              context.read<AppSessionCubit>().unlock();
            }
            if (state.isError) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Неверный код!'),
                  backgroundColor: Colors.red,
                ),
              );
            }
          },
          builder: (context, state) {
            return Container(
              decoration: const BoxDecoration(gradient: myGradient),
              child: SafeArea(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(height: 20),
                    const Icon(
                      Icons.lock_outline,
                      size: 50,
                      color: Colors.white,
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Введите PIN-код',
                      style: TextStyle(color: Colors.white, fontSize: 16),
                    ),
                    const SizedBox(height: 30),

                    // Индикаторы ввода (точки)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        4,
                            (index) => _buildDot(index < state.code.length),
                      ),
                    ),

                    const Spacer(),

                    // Основной блок цифр 1-9
                    Container(
                      constraints: const BoxConstraints(maxWidth: 320), // Сузил для лучшего выравнивания
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Column(
                        children: [
                          GridView.count(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(), // Отключил скролл
                            crossAxisCount: 3,
                            mainAxisSpacing: 15,
                            crossAxisSpacing: 15,
                            childAspectRatio: 1, // Квадратные кнопки
                            children: List.generate(
                              9,
                                  (index) => _keyButton(
                                context,
                                (index + 1).toString(),
                              ),
                            ),
                          ),

                          // Нижний ряд: Пустота, 0, Удалить
                          Padding(
                            padding: const EdgeInsets.only(top: 15),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                // Пустая область, равная по ширине кнопке
                                const Expanded(child: SizedBox()),

                                Expanded(child: _keyButton(context, "0")),

                                Expanded(
                                  child: IconButton(
                                    icon: const Icon(
                                      Icons.backspace_outlined,
                                      color: Colors.white,
                                      size: 28,
                                    ),
                                    onPressed: () => context
                                        .read<EnterAuthCubit>()
                                        .deleteDigit(),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 40),

                    // Отпечаток пальца
                    InkWell(
                      onTap: () => context
                          .read<EnterAuthCubit>()
                          .authenticateBiometrically(),
                      borderRadius: BorderRadius.circular(30),
                      child: const Padding(
                        padding: EdgeInsets.all(8.0),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.fingerprint,
                              color: Colors.white,
                              size: 55,
                            ),
                            SizedBox(height: 8),
                            Text(
                              "Использовать отпечаток",
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 30),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  // Метод для отрисовки точек PIN-кода
  Widget _buildDot(bool isFilled) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8),
      width: 14,
      height: 14,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 1.5),
        color: isFilled ? Colors.white : Colors.transparent,
      ),
    );
  }

  // Метод для отрисовки кнопок с цифрами
  Widget _keyButton(BuildContext context, String digit) {
    return TextButton(
      onPressed: () {
        // Предполагается, что в Cubit есть метод для добавления цифры
        context.read<EnterAuthCubit>().addDigit(digit);
      },
      style: TextButton.styleFrom(
        shape: const CircleBorder(),
        foregroundColor: Colors.white24, // Эффект нажатия
      ),
      child: Text(
        digit,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 32,
          fontWeight: FontWeight.w400,
        ),
      ),
    );
  }
}