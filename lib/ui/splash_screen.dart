import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../components/myGradient.dart';
// Раскомментируй и укажи правильный путь к следующему экрану
// import 'code_enter_page.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigateToNext();
  }

  Future<void> _navigateToNext() async {
    // Задержка в 2 секунды
    await Future.delayed(const Duration(seconds: 2));

    if (!mounted) return;
     context.go('/code_enter');

    // ВАРИАНТ 2: Стандартный Navigator
    /*
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const CodeEnterPage()), // Замени на свой экран
    );
    */
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(gradient: myGradient),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.account_balance_wallet_outlined,
              size: 80,
              color: Colors.white,
            ),
            SizedBox(height: 24),
            Text(
              'Finance Tracker',
              style: TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}