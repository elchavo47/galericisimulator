import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const Color primary = Color(0xFFFF7A00);
  static const Color primaryDark = Color(0xFFB94700);
  static const Color primaryLight = Color(0xFFFFAD42);
  static const Color secondary = Color(0xFF287DBD);
  static const Color secondaryLight = Color(0xFF64B5F6);
  static const Color gold = Color(0xFFFFB000);
  static const Color goldDark = Color(0xFFB96B00);
  static const Color success = Color(0xFF42D392);
  static const Color warning = Color(0xFFFFB020);
  static const Color danger = Color(0xFFFF5B5B);
  static const Color info = Color(0xFF48A9F8);
  static const Color bgDark = Color(0xFF090C10);
  static const Color bgCard = Color(0xFF141920);
  static const Color bgCardLight = Color(0xFF1D242D);
  static const Color textPrimary = Color(0xFFF7F2EA);
  static const Color textSecondary = Color(0xFFAFB7C2);
  static const Color textMuted = Color(0xFF727C89);
  static const Color divider = Color(0xFF2A313A);
  static const List<Color> primaryGradient = [Color(0xFFFF8A00), Color(0xFFCC4C00)];
  static const List<Color> goldGradient = [Color(0xFFFF9A18), Color(0xFF9D3700)];
  static const List<Color> dangerGradient = [danger, Color(0xFF9E2525)];
  static const List<Color> darkGradient = [Color(0xFF1B2028), Color(0xFF090C10)];
}

class AppTheme {
  static ThemeData get darkTheme => ThemeData(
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
        navigationBarTheme: const NavigationBarThemeData(
          backgroundColor: AppColors.bgCard,
          indicatorColor: Color(0x33FF7A00),
        ),
        splashFactory: InkRipple.splashFactory,
        highlightColor: Colors.transparent,
      );
}

extension MoneyFormat on double {
  String toTL({bool symbol = true}) {
    final isNegative = this < 0;
    final value = abs();
    final str = value.toStringAsFixed(0);
    final buffer = StringBuffer();
    var count = 0;
    for (var i = str.length - 1; i >= 0; i--) {
      buffer.write(str[i]);
      count++;
      if (count % 3 == 0 && i != 0) buffer.write('.');
    }
    final formatted = buffer.toString().split('').reversed.join();
    return "${isNegative ? '-' : ''}${symbol ? '₺' : ''}$formatted";
  }

  String toCompact() {
    if (abs() >= 1000000) return "${(this / 1000000).toStringAsFixed(1)}M ₺";
    if (abs() >= 1000) return "${(this / 1000).toStringAsFixed(0)}K ₺";
    return toTL();
  }
}
