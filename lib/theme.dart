import 'package:flutter/material.dart';

class AppColors {
  static const deepTeal = Color(0xFF173B43);
  static const teal = Color(0xFF075E63);
  static const slate = Color(0xFF52676C);
  static const grayGreen = Color(0xFF71898D);
  static const mint = Color(0xFFEEF5F4);
  static const orange = Color(0xFFA83D08);
  static const red = Color(0xFF9F2B26);
  static const yellow = Color(0xFFF5D34C);
}

ThemeData buildAppTheme() {
  final scheme = ColorScheme.fromSeed(seedColor: AppColors.teal).copyWith(
    primary: AppColors.teal,
    onPrimary: Colors.white,
    secondary: AppColors.orange,
    error: AppColors.red,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.mint,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.deepTeal,
      foregroundColor: Colors.white,
    ),
  );
}
