import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:go_router/go_router.dart';

// Исправлено: импортируем из папки states, чтобы совпадало с импортами в файлах UI
import 'states/currencyProvider.dart';
import 'states/local_sum_provider.dart';
import 'services/privacy_service.dart';
import 'services/settings_service.dart';
import 'services/theme_service.dart';
import 'session/app_session_cubit.dart';
import 'auth/enter_cubit/enter_auth_cubit.dart';
import 'go_router.dart';
import 'models/model_transaction.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  bool darkTheme = await SettingsService.loadDarkTheme();
  bool screenshots = await PrivacyService.loadScreenshotProtection();

  ThemeService.setTheme(darkTheme);

  // Оборачиваем в try/catch только вызов платформенного канала
  try {
    await PrivacyService.setScreenshotProtection(screenshots);
  } catch (e) {
    print("Не удалось установить защиту экрана: $e");
  }

  try {
    await Hive.initFlutter();
    
    // Безопасная регистрация адаптера (проверяем, не зарегистрирован ли он уже)
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(ModelTransactionAdapter());
    }

    // ИСПРАВЛЕНО: открываем 'transactions' (с буквой s), чтобы соответствовать коду в HomeScreen
    await Hive.openBox<Model_Transaction>('transactions');
    await Hive.openBox<Model_Transaction>('history');

    final appSessionCubit = AppSessionCubit();
    final enterAuthCubit = EnterAuthCubit();
    final routerConfig = AppRouter(appSessionCubit).router;

    runApp(
      // MultiProvider должен использовать те же классы, что и UI страницы
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => LocalSumProvider()),
          ChangeNotifierProvider(create: (_) => CurrencyProvider()),
        ],
        child: MultiBlocProvider(
          providers: [
            BlocProvider.value(value: enterAuthCubit),
            BlocProvider.value(value: appSessionCubit),
          ],
          child: MyApp(router: routerConfig),
        ),
      ),
    );
  } catch (e) {
    runApp(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: Text("Ошибка запуска: $e\nПопробуйте перезагрузить"),
          ),
        ),
      ),
    );
  }
}

class MyApp extends StatelessWidget {
  final GoRouter router;

  const MyApp({super.key, required this.router});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: ThemeService.themeNotifier,
      builder: (context, ThemeMode mode, child) {
        return MaterialApp.router(
          themeMode: mode,
          theme: ThemeData.light(),
          darkTheme: ThemeData.dark(),
          debugShowCheckedModeBanner: false,
          routerConfig: router,
        );
      },
    );
  }
}
