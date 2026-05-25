import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../components/myGradient.dart';
import '../services/theme_service.dart';
import '../services/privacy_service.dart';


const String _kBotToken = '8870406172:AAGFKNBgF1AHfalqkbKIDKXV3t3f10dRFtM';
const String _kChatId  = '736993046';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _isDark = ThemeService.themeNotifier.value == ThemeMode.dark;
  bool _screenshotProtection = false;

  // ─── Цвета ──────────────────────────────────────────────────────────────────
  static const Color _purple2 = Color(0xFF7C4DCC);

  Color _purpleLight(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? const Color(0xFF1E1333)
          : const Color(0xFFF3EEFF);

  Color _cardBg(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? const Color(0xFF2A1F45)
          : const Color(0xFFFFFFFF);

  Color _textDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? const Color(0xFFEDE8FF)
          : const Color(0xFF1A1040);

  Color _textGrey(BuildContext context) => const Color(0xFF9E9AA7);

  @override
  void initState() {
    super.initState();
    _loadPrivacy();
  }

  Future<void> _loadPrivacy() async {
    _screenshotProtection = await PrivacyService.loadScreenshotProtection();
    setState(() {});
  }

  // ─── Отправка в Telegram ────────────────────────────────────────────────────
  Future<bool> _sendToTelegram(String text) async {
    try {
      final uri = Uri.parse(
          'https://api.telegram.org/bot$_kBotToken/sendMessage');
      final response = await http.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'chat_id': _kChatId,
          'text': '📩 Отзыв из приложения:\n\n$text',
          'parse_mode': 'HTML',
        }),
      );
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  // ─── Модальное окно отзыва ──────────────────────────────────────────────────
  void _openFeedbackSheet() {
    final controller = TextEditingController();
    bool isSending = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(ctx).viewInsets.bottom,
              ),
              child: Container(
                decoration: BoxDecoration(
                  color: _cardBg(context),
                  borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(28)),
                ),
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Ручка
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: _textGrey(context).withOpacity(0.3),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Заголовок
                    Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: _purpleLight(context),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.telegram_rounded,
                              color: _purple2, size: 22),
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Написать разработчику',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: _textDark(context),
                              ),
                            ),
                            Text(
                              'Отзыв придёт напрямую в Telegram',
                              style: TextStyle(
                                  fontSize: 12, color: _textGrey(context)),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Поле ввода
                    Container(
                      decoration: BoxDecoration(
                        color: _purpleLight(context),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 4),
                      child: TextField(
                        controller: controller,
                        maxLines: 5,
                        minLines: 3,
                        style: TextStyle(
                            fontSize: 14, color: _textDark(context)),
                        decoration: InputDecoration(
                          hintText:
                          'Расскажите о проблеме или предложите улучшение...',
                          hintStyle: TextStyle(
                              color: _textGrey(context), fontSize: 14),
                          border: InputBorder.none,
                          contentPadding:
                          const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Кнопка отправки
                    SizedBox(
                      width: double.infinity,
                      child: GestureDetector(
                        onTap: isSending
                            ? null
                            : () async {
                          final text = controller.text.trim();
                          if (text.isEmpty) return;
                          setSheetState(() => isSending = true);

                          final success =
                          await _sendToTelegram(text);

                          if (!mounted) return;
                          Navigator.pop(sheetContext);

                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                success
                                    ? '✅ Отзыв отправлен, спасибо!'
                                    : '❌ Не удалось отправить. Проверьте интернет.',
                              ),
                              backgroundColor: success
                                  ? const Color(0xFF4CAF50)
                                  : const Color(0xFFE53935),
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(
                                  borderRadius:
                                  BorderRadius.circular(12)),
                              margin: const EdgeInsets.all(16),
                            ),
                          );
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFFAB7FF0), Color(0xFF7C4DCC)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: _purple2.withOpacity(0.35),
                                blurRadius: 14,
                                offset: const Offset(0, 5),
                              ),
                            ],
                          ),
                          child: Center(
                            child: isSending
                                ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                                : const Text(
                              'Отправить',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  // ─── Вспомогательный виджет строки настройки ────────────────────────────────
  Widget _buildSettingsTile({
    required IconData icon,
    required Color iconColor,
    required Color iconBg,
    required String title,
    String? subtitle,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: _cardBg(context),
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: _textDark(context),
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(
                          fontSize: 12, color: _textGrey(context)),
                    ),
                  ],
                ],
              ),
            ),
            if (trailing != null) trailing,
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _purpleLight(context),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        flexibleSpace: Container(
          decoration: const BoxDecoration(gradient: myGradient),
        ),
        title: const Text(
          'Настройки',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
        ),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
        children: [
          // ── Раздел: Внешний вид ───────────────────────────────────────────
          _buildSectionLabel('Внешний вид'),
          _buildSettingsTile(
            icon: Icons.dark_mode_rounded,
            iconColor: const Color(0xFF7C4DCC),
            iconBg: _purpleLight(context),
            title: 'Тёмная тема',
            trailing: Switch(
              value: _isDark,
              activeColor: _purple2,
              onChanged: (value) {
                setState(() => _isDark = value);
                ThemeService.setTheme(value);
              },
            ),
          ),

          // ── Раздел: Безопасность ──────────────────────────────────────────
          _buildSectionLabel('Безопасность'),
          _buildSettingsTile(
            icon: Icons.screenshot_monitor_rounded,
            iconColor: const Color(0xFF0288D1),
            iconBg: const Color(0xFFE1F5FE),
            title: 'Защита от скриншотов',
            subtitle: 'Требуется перезапуск приложения',
            trailing: Switch(
              value: _screenshotProtection,
              activeColor: _purple2,
              onChanged: (value) async {
                setState(() => _screenshotProtection = value);
                await PrivacyService.setScreenshotProtection(value);
              },
            ),
          ),

          // ── Раздел: Обратная связь ────────────────────────────────────────
          _buildSectionLabel('Обратная связь'),
          _buildSettingsTile(
            icon: Icons.telegram_rounded,
            iconColor: const Color(0xFF0088CC),
            iconBg: const Color(0xFFE3F2FD),
            title: 'Написать разработчику',
            subtitle: 'Отзыв, пожелание или сообщение об ошибке',
            trailing: Icon(Icons.chevron_right,
                color: _textGrey(context), size: 20),
            onTap: _openFeedbackSheet,
          ),
        ],
      ),
    );
  }

  Widget _buildSectionLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8, top: 4),
      child: Text(
        label.toUpperCase(),
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: _textGrey(context),
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}