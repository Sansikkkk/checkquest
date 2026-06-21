import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  // Base
  static const white = Color(0xFFFFFFFF);
  static const offWhite = Color(0xFFF7F6F2);
  static const paper = Color(0xFFF2F0EB);
  static const line = Color(0xFFE8E5DF);
  static const line2 = Color(0xFFD8D4CC);
  static const muted = Color(0xFFA09A90);
  static const ink = Color(0xFF3D3830);

  // Dark
  static const dark = Color(0xFF1A1714);
  static const dark2 = Color(0xFF2D2924);

  // Accents
  static const accent = Color(0xFFFF4400);
  static const accent2 = Color(0xFFFF7A00);
  static const green = Color(0xFF00B341);
  static const blue = Color(0xFF0066FF);
  static const red = Color(0xFFE8001E);
  static const yellow = Color(0xFFF5C518);

  // Tiers
  static const common = Color(0xFF00B341);
  static const rare = Color(0xFF0066FF);
  static const trash = Color(0xFFE8001E);
}

class AppTheme {
  static ThemeData get theme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.light(
        primary: AppColors.accent,
        secondary: AppColors.accent2,
        surface: AppColors.offWhite,
        background: AppColors.paper,
        onPrimary: AppColors.white,
        onSecondary: AppColors.white,
        onSurface: AppColors.dark,
      ),
      scaffoldBackgroundColor: AppColors.paper,
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.dark,
        foregroundColor: AppColors.white,
        elevation: 0,
        titleTextStyle: AppTextStyles.heading2.copyWith(color: AppColors.white),
      ),
      textTheme: GoogleFonts.dmSansTextTheme(),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.accent,
          foregroundColor: AppColors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
          padding: const EdgeInsets.symmetric(vertical: 18),
          textStyle: AppTextStyles.buttonLabel,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(4),
          borderSide: BorderSide(color: AppColors.line, width: 1.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(4),
          borderSide: BorderSide(color: AppColors.line, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(4),
          borderSide: BorderSide(color: AppColors.accent, width: 1.5),
        ),
        labelStyle: AppTextStyles.mono.copyWith(
          fontSize: 10,
          letterSpacing: 1.5,
          color: AppColors.muted,
        ),
        hintStyle: GoogleFonts.dmSans(color: AppColors.muted, fontWeight: FontWeight.w400),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
    );
  }
}

class AppTextStyles {
  // Display — Bebas Neue
  static TextStyle get display => GoogleFonts.bebasNeue(
    fontSize: 88, letterSpacing: 6, color: AppColors.dark,
  );

  static TextStyle get heading1 => GoogleFonts.bebasNeue(
    fontSize: 48, letterSpacing: 4, color: AppColors.dark,
  );

  static TextStyle get heading2 => GoogleFonts.bebasNeue(
    fontSize: 36, letterSpacing: 3, color: AppColors.dark,
  );

  static TextStyle get heading3 => GoogleFonts.bebasNeue(
    fontSize: 24, letterSpacing: 3, color: AppColors.dark,
  );

  static TextStyle get heading4 => GoogleFonts.bebasNeue(
    fontSize: 20, letterSpacing: 2, color: AppColors.dark,
  );

  static TextStyle get sectionTitle => GoogleFonts.bebasNeue(
    fontSize: 18, letterSpacing: 3, color: AppColors.dark,
  );

  // Body — DM Sans
  static TextStyle get bodyLarge => GoogleFonts.dmSans(
    fontSize: 16, fontWeight: FontWeight.w500, color: AppColors.dark,
  );

  static TextStyle get body => GoogleFonts.dmSans(
    fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.dark,
  );

  static TextStyle get bodySmall => GoogleFonts.dmSans(
    fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.ink,
  );

  // Mono — Space Mono
  static TextStyle get mono => GoogleFonts.spaceMono(
    fontSize: 11, letterSpacing: 1, color: AppColors.muted,
  );

  static TextStyle get monoSmall => GoogleFonts.spaceMono(
    fontSize: 9, letterSpacing: 1, color: AppColors.muted,
  );

  static TextStyle get monoTiny => GoogleFonts.spaceMono(
    fontSize: 8, letterSpacing: 0.8, color: AppColors.muted,
  );

  // Button
  static TextStyle get buttonLabel => GoogleFonts.bebasNeue(
    fontSize: 22, letterSpacing: 4, color: AppColors.white,
  );
}

// Shadow helpers
class AppShadows {
  static List<BoxShadow> get sm => [
    BoxShadow(color: const Color(0x0F1A1714), blurRadius: 8, offset: const Offset(0, 2)),
  ];

  static List<BoxShadow> get md => [
    BoxShadow(color: const Color(0x1A1A1714), blurRadius: 24, offset: const Offset(0, 6)),
  ];

  static List<BoxShadow> get lg => [
    BoxShadow(color: const Color(0x241A1714), blurRadius: 48, offset: const Offset(0, 16)),
  ];

  static List<BoxShadow> get accentGlow => [
    BoxShadow(color: AppColors.accent.withOpacity(0.35), blurRadius: 24, offset: const Offset(0, 6)),
  ];
}
