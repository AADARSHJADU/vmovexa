import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

class AppTheme {
  static ThemeData get lightTheme {
    final baseTheme = ThemeData.light();
    const colors = AppColorScheme.light;
    return baseTheme.copyWith(
      brightness: Brightness.light,
      scaffoldBackgroundColor: colors.background,
      primaryColor: colors.primaryButtonBlue,
      cardColor: colors.cardBg,
      dividerColor: colors.divider,
      colorScheme: ColorScheme.light(
        primary: colors.primaryButtonBlue,
        secondary: colors.accentPurple,
        surface: colors.surface,
        onPrimary: Colors.white,
        onSurface: colors.textPrimary,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: colors.surface,
        foregroundColor: colors.textPrimary,
        elevation: 0,
        iconTheme: IconThemeData(color: colors.iconPrimary),
      ),
      textTheme: GoogleFonts.interTextTheme(
        baseTheme.textTheme,
      ).apply(
        bodyColor: colors.textPrimary,
        displayColor: colors.textPrimary,
      ),
      extensions: const <ThemeExtension<dynamic>>[
        AppColorScheme.light,
      ],
    );
  }

  static ThemeData get darkTheme {
    final baseTheme = ThemeData.dark();
    const colors = AppColorScheme.dark;
    return baseTheme.copyWith(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: colors.background,
      primaryColor: colors.primaryButtonBlue,
      cardColor: colors.cardBg,
      dividerColor: colors.divider,
      colorScheme: ColorScheme.dark(
        primary: colors.primaryButtonBlue,
        secondary: colors.accentPurple,
        surface: colors.surface,
        onPrimary: Colors.white,
        onSurface: colors.textPrimary,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: colors.surface,
        foregroundColor: colors.textPrimary,
        elevation: 0,
        iconTheme: IconThemeData(color: colors.iconPrimary),
      ),
      // Set Raleway globally so all Text widgets across the app automatically use Raleway
      /*textTheme: GoogleFonts.ralewayTextTheme(baseTheme.textTheme).apply(
        bodyColor: AppColors.textPrimary,
        displayColor: AppColors.textPrimary,
      ),*/
      textTheme: GoogleFonts.interTextTheme(
        baseTheme.textTheme,
      ).apply(
        bodyColor: colors.textPrimary,
        displayColor: colors.textPrimary,
      ),
      extensions: const <ThemeExtension<dynamic>>[
        AppColorScheme.dark,
      ],
    );
  }

  static const Color gradientBlue = Color(0xff1C68FD);
  static const Color gradientPink = Color(0xffDA29F4);

  static const LinearGradient primaryGradient = LinearGradient(
    colors: [
      gradientBlue,
      gradientPink,
    ],
  );
}
