import 'package:flutter/material.dart';

/// Professional LMS palette — clean, corporate, easy on eyes.
class AppColors {
  AppColors._();

  static const Color primary = Color(0xFF2D4A6F);
  static const Color primaryLight = Color(0xFF4A6B94);
  static const Color primaryDark = Color(0xFF1E3349);

  static const Color secondary = Color(0xFF0D9488);
  static const Color secondaryLight = Color(0xFF2DD4BF);

  static const Color accent = Color(0xFFD97706);
  static const Color accentSoft = Color(0xFFFFF7ED);

  static const Color background = Color(0xFFF1F5F9);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceMuted = Color(0xFFF8FAFC);

  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF64748B);
  static const Color textTertiary = Color(0xFF94A3B8);
  static const Color textOnDark = Color(0xFFF8FAFC);

  static const Color success = Color(0xFF059669);
  static const Color error = Color(0xFFDC2626);
  static const Color warning = Color(0xFFD97706);
  static const Color info = Color(0xFF2563EB);

  static const Color divider = Color(0xFFE2E8F0);

  static const LinearGradient headerGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF2D4A6F), Color(0xFF0D9488)],
  );

  static const LinearGradient softBgGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFE2E8F0), Color(0xFFF1F5F9)],
  );

  static Color attendanceColor(double pct) {
    if (pct >= 85) return success;
    if (pct >= 75) return warning;
    return error;
  }

  static List<BoxShadow> cardShadow({double opacity = 0.06}) => [
        BoxShadow(
          color: const Color(0xFF0F172A).withOpacity(opacity),
          blurRadius: 16,
          offset: const Offset(0, 4),
        ),
      ];
}
