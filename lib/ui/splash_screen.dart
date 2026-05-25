import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lottie/lottie.dart';
import '../components/myGradient.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _nameAnim;

  @override
  void initState() {
    super.initState();

    _nameAnim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _navigateToNext();
  }

  @override
  void dispose() {
    _nameAnim.dispose();
    super.dispose();
  }

  Future<void> _navigateToNext() async {
    await Future.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;
    _nameAnim.forward();

    await Future.delayed(const Duration(milliseconds: 1600));
    if (!mounted) return;
    context.go('/code_enter');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(gradient: myGradient),
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Lottie на весь экран
            Positioned.fill(
              child: Lottie.asset(
                'assets/lottie/splash p.json',
                fit: BoxFit.contain,
                repeat: false,
              ),
            ),

            Positioned(
              bottom: 72,
              left: 0,
              right: 0,
              child: FadeTransition(
                opacity: _nameAnim,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, 0.3),
                    end: Offset.zero,
                  ).animate(CurvedAnimation(
                    parent: _nameAnim,
                    curve: Curves.easeOut,
                  )),
                  child: const Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Finance Tracker',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Управляй своими финансами',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                          letterSpacing: 0.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}