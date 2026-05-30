import 'package:flutter/material.dart';

class ChartColorScheme {
  final String name;
  final Color primary;
  final Color cardBg;
  final Color textColor;
  final Color lineColor;

  const ChartColorScheme({
    required this.name,
    required this.primary,
    required this.cardBg,
    required this.textColor,
    required this.lineColor,
  });
}

class ColorSchemes {
  static const List<ChartColorScheme> schemes = [
    ChartColorScheme(name: 'Blue', primary: Color(0xFF2196F3), cardBg: Color(0xFFE3F2FD), textColor: Color(0xFF1565C0), lineColor: Color(0xFF64B5F6)),
    ChartColorScheme(name: 'Purple', primary: Color(0xFF9C27B0), cardBg: Color(0xFFF3E5F5), textColor: Color(0xFF6A1B9A), lineColor: Color(0xFFBA68C8)),
    ChartColorScheme(name: 'Teal', primary: Color(0xFF009688), cardBg: Color(0xFFE0F2F1), textColor: Color(0xFF00695C), lineColor: Color(0xFF4DB6AC)),
    ChartColorScheme(name: 'Orange', primary: Color(0xFFFF9800), cardBg: Color(0xFFFFF3E0), textColor: Color(0xFFE65100), lineColor: Color(0xFFFFB74D)),
    ChartColorScheme(name: 'Rose', primary: Color(0xFFE91E63), cardBg: Color(0xFFFCE4EC), textColor: Color(0xFF880E4F), lineColor: Color(0xFFF06292)),
    ChartColorScheme(name: 'Slate', primary: Color(0xFF455A64), cardBg: Color(0xFFECEFF1), textColor: Color(0xFF263238), lineColor: Color(0xFF90A4AE)),
    ChartColorScheme(name: 'Emerald', primary: Color(0xFF4CAF50), cardBg: Color(0xFFE8F5E9), textColor: Color(0xFF2E7D32), lineColor: Color(0xFF81C784)),
    ChartColorScheme(name: 'Dark', primary: Color(0xFF37474F), cardBg: Color(0xFF263238), textColor: Color(0xFFFFFFFF), lineColor: Color(0xFF546E7A)),
  ];

  static Color colorFromIndex(int index) => schemes[index % schemes.length].primary;
}
