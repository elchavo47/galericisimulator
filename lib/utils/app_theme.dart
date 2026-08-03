import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const Color primary = Color(0xFF1B8A3E);
  static const Color primaryDark = Color(0xFF0D5C26);
  static const Color primaryLight = Color(0xFF4CC96B);

  static const Color secondary = Color(0xFF1976D2);
  static const Color secondaryLight = Color(0xFF42A5F5);

  static const Color gold = Color(0xFFD4AF37);
  static const Color goldDark = Color(0xFF9C7A1E);

  static const Color success = Color(0xFF2ECC71);
  static const Color warning = Color(0xFFFF9800);
  static const Color danger = Color(0xFFE74C3C);
  static const Color info = Color(0xFF3498DB);

  static const Color bgDark = Color(0xFF0F1115);
  static const Color bgCard = Color(0xFF1A1D24);
  static const Color bgCardLight = Color(0xFF22262F);

  static const Color textPrimary = Color(0xFFF5F6FA);
  static const Color textSecondary = Color(0xFF9CA3AF);
  static const Color textMuted = Color(0xFF6B7280);

  static const Color divider = Color(0xFF2A2E38);

  static const List<Color> primaryGradient = [primary, primaryDark];
  static const List<Color> goldGradient = [gold, goldDark];
  static const List<Color> dangerGradient = [danger, Color(0xFFB03A2E)];
  static const List<Color> darkGradient = [Color(0xFF181B22), Color(0xFF0F1115)];
}

class AppTheme {
  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.bgDark,
      primaryColor: AppColors.primary,
      fontFamily: GoogleFonts.plusJakartaSans().fontFamily,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.primary,
        secondary: AppColors.gold,
        surface: AppColors.bgCard,
        error: AppColors.danger,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      textTheme: GoogleFonts.plusJakartaSansTextTheme(ThemeData.dark().textTheme),
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
    );
  }
}

extension MoneyFormat on double {
  String toTL({bool symbol = true}) {
    final isNegative = this < 0;
    final value = abs();
    final str = value.toStringAsFixed(0);
    final buffer = StringBuffer();
    int count = 0;
    for (int i = str.length - 1; i >= 0; i--) {
      buffer.write(str[i]);
      count++;
      if (count % 3 == 0 && i != 0) buffer.write('.');
    }
    final formatted = buffer.toString().split('').reversed.join('');
    return "${isNegative ? '-' : ''}${symbol ? '₺' : ''}$formatted";
  }

  String toCompact() {
    if (this >= 1000000) return "${(this / 1000000).toStringAsFixed(1)}M ₺";
    if (this >= 1000) return "${(this / 1000).toStringAsFixed(0)}K ₺";
    return toTL();
  }
}
