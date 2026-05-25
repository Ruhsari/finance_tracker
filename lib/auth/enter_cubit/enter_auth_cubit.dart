import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';
import '../enter_state/enter_auth_state.dart';

class EnterAuthCubit extends Cubit<EnterAuthState> {
  EnterAuthCubit() : super(EnterAuthState()) {
    checkInitialStatus();
  }

  final _storage = const FlutterSecureStorage();
  final _auth = LocalAuthentication();

  void checkInitialStatus() async {
    String? savedPin = await _storage.read(key: 'user_pin');
    if (savedPin == null) {
      // Если PIN не найден, значит это первый запуск(регистрация):
      emit(state.copyWith(isFirstRun: true));
    } else {
      emit(state.copyWith(isFirstRun: false));
    }
  }

  void addDigit(String digit) async {
    if (state.code.length < 4) {
      final newCode = state.code + digit;
      emit(state.copyWith(code: newCode));
      if (newCode.length == 4) {
        await Future.delayed(const Duration(milliseconds: 300));
        _verifyCode(newCode);
      }
    }
  }

  void deleteDigit() {
    if (state.code.isNotEmpty) {
      emit(
        state.copyWith(code: state.code.substring(0, state.code.length - 1)),
      );
    }
  }

  void _verifyCode(String inputCode) async {
    String? savedPin = await _storage.read(key: 'user_pin');
    if (inputCode == savedPin) {
      emit(state.copyWith(isSuccess: true, isError: false));
    } else {
      emit(state.copyWith(isError: true, code: ''));
    }
  }

  // --- ДОБАВЛЕННЫЙ МЕТОД ---
  Future<void> authenticateBiometrically() async {
    try {
      // 1. Проверяем, поддерживает ли устройство биометрию
      final bool canAuthenticateWithBiometrics = await _auth.canCheckBiometrics;
      final bool canAuthenticate = canAuthenticateWithBiometrics || await _auth.isDeviceSupported();

      if (!canAuthenticate) {
        return;
      }

      // 2. Вызываем системное окно сканирования
      final bool didAuthenticate = await _auth.authenticate(
        localizedReason: 'Приложите палец для входа',
        options: const AuthenticationOptions(
          biometricOnly: true,
          stickyAuth: true,
          useErrorDialogs: true, // Позволяет Android самому показывать системные ошибки
        ),
      );

      // 3. Обрабатываем результат
      if (didAuthenticate) {
        emit(state.copyWith(isSuccess: true, isError: false));
      } else {
        // Пользователь отменил ввод.
        // Важно: НЕ ставим isError: true, чтобы не триггерить плашку "Неверный код"
        emit(state.copyWith(isError: false));
      }
    } catch (e) {
      print("Ошибка сканера отпечатка: $e");
      // Ошибка (например, нет сохраненных отпечатков).
      // Тоже НЕ ставим isError: true.
      emit(state.copyWith(isError: false));
    }
  }


  void resetState() {
    emit(
      EnterAuthState(
        code: '',
        isSuccess: false,
        isError: false,
        isFirstRun: state.isFirstRun,
      ),
    );
  }
}