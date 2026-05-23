import 'package:flutter/material.dart';

class MyText extends StatelessWidget {
  final String text;
  final double fontSize;
  final FontWeight fontWeight;
  final Color? color;
  final TextAlign textAlign;
  final int? maxLines;
  final TextOverflow? overflow;

  const MyText({
    super.key,
    required this.text,
    this.fontSize = 14.0,
    this.fontWeight = FontWeight.normal,
    this.color,
    this.textAlign = TextAlign.left,
    this.maxLines,
    this.overflow,
  });

  // Пресет для крупных заголовков (например, "My Wallet" или баланс)
  const MyText.title(
      this.text, {
        super.key,
        this.fontSize = 24.0,
        this.fontWeight = FontWeight.bold,
        this.color,
        this.textAlign = TextAlign.left,
        this.maxLines,
        this.overflow,
      });

  // Пресет для подписей (например, дата или мелкий шрифт USD)
  const MyText.caption(
      this.text, {
        super.key,
        this.fontSize = 12.0,
        this.fontWeight = FontWeight.normal,
        this.color = Colors.grey,
        this.textAlign = TextAlign.left,
        this.maxLines,
        this.overflow,
      });

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
      style: TextStyle(
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color ?? Theme.of(context).textTheme.bodyMedium?.color,
      ),
    );
  }
}