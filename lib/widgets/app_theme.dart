import 'package:flutter/material.dart';

class AppTheme {
  static const List<String> themeNames = ['温柔粉紫', '极简白绿', '暗色高级', '明亮可爱'];

  static const List<Color> _seeds = [
    Color(0xFF8E7CC3),
    Color(0xFF4CAF88),
    Color(0xFF5B6EE1),
    Color(0xFFFF8FA3),
  ];

  static ThemeData data(int index, String customHex) {
    final isDark = index == 2;
    final seed = index >= _seeds.length ? _parseHex(customHex) : _seeds[index];
    final scheme = ColorScheme.fromSeed(
      seedColor: seed,
      brightness: isDark ? Brightness.dark : Brightness.light,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: isDark ? const Color(0xFF151722) : null,
      cardTheme: CardThemeData(
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        color: isDark ? const Color(0xFF202335) : Colors.white,
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
      ),
    );
  }

  static Color colorFor(int index, String customHex) =>
      index >= _seeds.length ? _parseHex(customHex) : _seeds[index];

  static Color _parseHex(String hex) {
    final clean = hex.replaceAll('#', '');
    if (clean.length == 6) {
      return Color(int.parse('FF$clean', radix: 16));
    }
    if (clean.length == 8) {
      return Color(int.parse(clean, radix: 16));
    }
    return _seeds[0];
  }
}
