import 'package:flutter/material.dart';

const plum = Color(0xFF3A1D4A);
const plumDeep = Color(0xFF241030);
const plumSoft = Color(0xFF5A3A6C);
const coral = Color(0xFFFF5A4E);

const spineColors = <Color>[
  Color(0xFFFF5A4E),
  Color(0xFF7B4FA0),
  Color(0xFF2F6F8F),
  Color(0xFFF2C6D8),
  Color(0xFFE8E1D0),
  Color(0xFF5B2A6E),
  Color(0xFFFF8A3D),
  Color(0xFFC9A7F0),
  Color(0xFF1F4E5F),
  Color(0xFFFFB8A8),
];

Color bookColor(String seed) {
  var h = 0;
  for (final c in seed.codeUnits) {
    h = (h * 31 + c) & 0x7fffffff;
  }
  return spineColors[h % spineColors.length];
}

Color onColor(Color c) =>
    c.computeLuminance() > 0.45 ? const Color(0xFF21152B) : Colors.white;

ThemeData buildTheme(Brightness brightness) {
  final light = brightness == Brightness.light;
  final scheme = ColorScheme.fromSeed(
    seedColor: plum,
    brightness: brightness,
  ).copyWith(tertiary: coral, onTertiary: Colors.white);
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor:
        light ? const Color(0xFFFBF8FF) : const Color(0xFF17101D),
    appBarTheme: const AppBarTheme(
      backgroundColor: plum,
      foregroundColor: Colors.white,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: coral,
      foregroundColor: Colors.white,
    ),
    inputDecorationTheme: InputDecorationTheme(
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      filled: true,
      fillColor: light ? Colors.white : const Color(0xFF211729),
    ),
  );
}
