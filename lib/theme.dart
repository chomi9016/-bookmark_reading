import 'package:flutter/material.dart';

/// 미니멀 · 종이 느낌 팔레트
class AppColors {
  static const paper = Color(0xFFF7F4EE); // 배경 (미색 종이)
  static const card = Color(0xFFFFFFFF);
  static const ink = Color(0xFF2B2A28); // 본문 글자
  static const inkSoft = Color(0xFF8A857C); // 보조 글자
  static const line = Color(0xFFE7E1D5); // 구분선
  static const green = Color(0xFF3F6B5B); // 주요 색 (짙은 초록 표지)
  static const ribbon = Color(0xFFC0533A); // 책갈피 끈 색 (포인트)
  static const star = Color(0xFFD9A441); // 별점

  /// 책등 색 (제목에 따라 고정)
  static const spines = <Color>[
    Color(0xFF3F6B5B),
    Color(0xFF5B6E8C),
    Color(0xFF8C5B4A),
    Color(0xFF6E6A4F),
    Color(0xFF7A5C7E),
    Color(0xFF4F7A7A),
    Color(0xFF9A7A4A),
    Color(0xFF5E5E5E),
  ];

  static Color spineFor(String title) {
    var sum = 0;
    for (final c in title.codeUnits) {
      sum = (sum * 31 + c) & 0x7fffffff;
    }
    return spines[sum % spines.length];
  }
}

ThemeData buildAppTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.green,
    primary: AppColors.green,
    surface: AppColors.paper,
    onSurface: AppColors.ink,
  );

  final border = OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: const BorderSide(color: AppColors.line),
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.paper,
    dividerColor: AppColors.line,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.paper,
      foregroundColor: AppColors.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
    ),
    cardTheme: CardThemeData(
      color: AppColors.card,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: AppColors.line),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.card,
      border: border,
      enabledBorder: border,
      focusedBorder: border.copyWith(
        borderSide: const BorderSide(color: AppColors.green, width: 1.4),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: AppColors.paper,
      elevation: 0,
      indicatorColor: AppColors.green.withValues(alpha: 0.12),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: AppColors.green,
      foregroundColor: Colors.white,
      elevation: 1,
    ),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
  );
}
