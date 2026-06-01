import 'package:flutter/material.dart';

class AppColors {
  // Primary dark RPG theme
  static const Color background = Color(0xFF0A0E1A);
  static const Color surface = Color(0xFF141829);
  static const Color surfaceLight = Color(0xFF1E2340);
  static const Color cardBg = Color(0xFF1A1F35);
  static const Color cardBgLight = Color(0xFF222845);

  // Accent colors
  static const Color primary = Color(0xFF6C5CE7);       // Purple
  static const Color primaryLight = Color(0xFF8B7CF6);
  static const Color secondary = Color(0xFF00D2FF);      // Cyan
  static const Color secondaryLight = Color(0xFF4DE8FF);
  static const Color accent = Color(0xFFFF6B9D);         // Pink
  static const Color gold = Color(0xFFFFD93D);           // Gold for XP
  static const Color goldDark = Color(0xFFE8B800);

  // Status colors
  static const Color success = Color(0xFF00E676);
  static const Color successDark = Color(0xFF00C853);
  static const Color warning = Color(0xFFFFAB00);
  static const Color danger = Color(0xFFFF5252);
  static const Color dangerDark = Color(0xFFD32F2F);

  // HP bar colors
  static const Color hpFull = Color(0xFF00E676);
  static const Color hpMid = Color(0xFFFFAB00);
  static const Color hpLow = Color(0xFFFF5252);

  // Text colors
  static const Color textPrimary = Color(0xFFE8E8F0);
  static const Color textSecondary = Color(0xFF9CA3C0);
  static const Color textMuted = Color(0xFF5A6180);

  // Habit-specific colors
  static const Color cigaretteColor = Color(0xFFFF6B35);   // Orange
  static const Color weedColor = Color(0xFF4CAF50);         // Green
  static const Color pornColor = Color(0xFFE040FB);          // Magenta
  static const Color traumaColor = Color(0xFFFF5252);        // Red

  // Habit gradient pairs
  static const List<Color> cigaretteGradient = [Color(0xFFFF6B35), Color(0xFFFF8F65)];
  static const List<Color> weedGradient = [Color(0xFF4CAF50), Color(0xFF81C784)];
  static const List<Color> pornGradient = [Color(0xFFE040FB), Color(0xFFEA80FC)];
  static const List<Color> traumaGradient = [Color(0xFFFF5252), Color(0xFFFF8A80)];

  // Level colors
  static const List<Color> xpBarGradient = [Color(0xFF6C5CE7), Color(0xFF00D2FF)];
  static const List<Color> legendaryGradient = [Color(0xFFFFD93D), Color(0xFFFF6B9D)];
}
