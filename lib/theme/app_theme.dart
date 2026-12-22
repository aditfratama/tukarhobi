import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const ink = Color(0xFF111111);
  static const cream = Color(0xFFFFF4D6);
  static const peach = Color(0xFFFFC76B);
  static const lime = Color(0xFFC9F26C);
  static const pink = Color(0xFFFFA8F2);
  static const sky = Color(0xFF8ED2FF);
  static const lilac = Color(0xFFB8A4FF);
  static const coral = Color(0xFFFF8A6B);

  // Warna yang dipakai bergantian untuk kartu postingan.
  static const List<Color> kartu = [lime, pink, sky, coral, lilac];
}

class AppTheme {
  static const double garis = 2.5;
  static const BorderSide _border = BorderSide(color: AppColors.ink, width: garis);

  static ThemeData light() {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: const ColorScheme.light(
        primary: AppColors.ink,
        onPrimary: Colors.white,
        secondary: AppColors.lime,
        onSecondary: AppColors.ink,
        surface: Colors.white,
        onSurface: AppColors.ink,
        error: Color(0xFFD62828),
        onError: Colors.white,
        outline: AppColors.ink,
      ),
    );

    TextStyle g(TextStyle? s) =>
        GoogleFonts.spaceGrotesk(textStyle: s, color: AppColors.ink);
    final t = base.textTheme;
    final text = TextTheme(
      displayLarge: g(t.displayLarge),
      displayMedium: g(t.displayMedium),
      displaySmall: g(t.displaySmall),
      headlineLarge: g(t.headlineLarge),
      headlineMedium: g(t.headlineMedium),
      headlineSmall: g(t.headlineSmall),
      titleLarge: g(t.titleLarge),
      titleMedium: g(t.titleMedium),
      titleSmall: g(t.titleSmall),
      bodyLarge: g(t.bodyLarge),
      bodyMedium: g(t.bodyMedium),
      bodySmall: g(t.bodySmall),
      labelLarge: g(t.labelLarge),
      labelMedium: g(t.labelMedium),
      labelSmall: g(t.labelSmall),
    );

    OutlineInputBorder kotak(Color c, [double w = garis]) {
      return OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: c, width: w),
      );
    }

    const merah = Color(0xFFD62828);
    final tombolTeks = GoogleFonts.spaceGrotesk(
      fontSize: 16,
      fontWeight: FontWeight.w700,
    );

    return base.copyWith(
      scaffoldBackgroundColor: AppColors.cream,
      textTheme: text,
      primaryTextTheme: text,
      appBarTheme: AppBarThemeData(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        foregroundColor: AppColors.ink,
        titleTextStyle: GoogleFonts.spaceGrotesk(
          fontSize: 28,
          fontWeight: FontWeight.w800,
          color: AppColors.ink,
        ),
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: _border,
        ),
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: kotak(AppColors.ink),
        enabledBorder: kotak(AppColors.ink),
        disabledBorder: kotak(Colors.black45),
        focusedBorder: kotak(AppColors.ink, 3.5),
        errorBorder: kotak(merah),
        focusedErrorBorder: kotak(merah, 3.5),
        labelStyle: const TextStyle(
          color: AppColors.ink,
          fontWeight: FontWeight.w600,
        ),
        floatingLabelStyle: const TextStyle(
          color: AppColors.ink,
          fontWeight: FontWeight.w700,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.ink,
          foregroundColor: Colors.white,
          disabledBackgroundColor: Colors.black54,
          disabledForegroundColor: Colors.white70,
          minimumSize: const Size(0, 54),
          shape: const StadiumBorder(),
          textStyle: tombolTeks,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.ink,
          backgroundColor: Colors.white,
          minimumSize: const Size(0, 48),
          side: _border,
          shape: const StadiumBorder(),
          textStyle: tombolTeks,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.ink,
          textStyle: tombolTeks,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.ink,
        behavior: SnackBarBehavior.floating,
        contentTextStyle: GoogleFonts.spaceGrotesk(
          color: Colors.white,
          fontWeight: FontWeight.w600,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: _border,
        ),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: AppColors.ink,
        unselectedLabelColor: const Color(0xFF555555),
        indicatorColor: AppColors.ink,
        dividerColor: Colors.transparent,
        labelStyle: GoogleFonts.spaceGrotesk(
          fontSize: 15,
          fontWeight: FontWeight.w700,
        ),
      ),
      dividerTheme: const DividerThemeData(color: AppColors.ink, thickness: 2),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.ink,
      ),
    );
  }
}