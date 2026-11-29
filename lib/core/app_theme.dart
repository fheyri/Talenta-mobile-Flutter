import 'package:flutter/material.dart';

class AppColors {
  // Warna Utama dari Desain Figma
  static const primary = Color(0xFF315EE8);
  static const primaryDark = Color(0xFF2563EB);
  static const royalNavy = Color(0xFF0A2090);
  static const authGradientStart = Color(0xFF0A2090); // Kiri bawah login & register
  static const authGradientMid = Color(0xFF1B4EC9);   // Tengah gradasi
  static const authGradientEnd = Color(0xFF3B8CEB);   // Kanan atas
  static const primaryGradientStart = Color(0xFF2F5FE6); // Kiri bawah
  static const primaryGradientEnd = Color(0xFF438EF5);   // Kanan atas

  // Teks & Gelap
  static const navy = Color(0xFF052C66);
  static const textDark = Color(0xFF0F172A);
  static const textSecondary = Color(0xFF4A6585);
  static const textMuted = Color(0xFF64748B);
  static const textLight = Color(0xFF94A3B8);

  // Background & Permukaan
  static const scaffoldBg = Colors.white;
  static const headerGradientStart = Color(0xFFE4F0FD);
  static const headerGradientEnd = Colors.white;
  static const cardBackground = Color(0xFFF4F7FC);
  static const cardSoft = Color(0xFFF1F5F9);
  static const iconBoxBg = Color(0xFFF1F5F9);

  // Border & Garis
  static const border = Color(0xFFD6DFF0);
  static const borderLight = Color(0xFFE2E8F0);
  static const cardBorderPurple = Color(0xFFE9D5FF);

  // Chips & Badges
  static const chipBg = Color(0xFFDCEBFC);
  static const chipText = Color(0xFF1D4ED8);
  static const circleIconBg = Color(0xFFDCEBFC);
  static const progressTrack = Color(0xFFCBD5E1);

  // Status & Utility
  static const hint = Color(0xFF8A94A6);
  static const greyButton = Color(0xFFDEDEDE);
  static const greyButtonText = Color(0xFF315EE8);
  static const avatarPlaceholder = Color(0xFFD9D9D9);
  static const error = Color(0xFFD64545);
  static const success = Color(0xFF16A34A);
}

ThemeData buildTheme() {
  return ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      primary: AppColors.primary,
    ),
    scaffoldBackgroundColor: AppColors.scaffoldBg,
  );
}
