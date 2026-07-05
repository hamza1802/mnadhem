import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'color_tokens.dart';

class AppTheme {
  AppTheme._();

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.windows: ZoomPageTransitionsBuilder(),
          TargetPlatform.linux: ZoomPageTransitionsBuilder(),
          TargetPlatform.macOS: ZoomPageTransitionsBuilder(),
        },
      ),
      scaffoldBackgroundColor: ColorTokens.background,
      colorScheme: const ColorScheme.light(
        background: ColorTokens.background,
        surface: ColorTokens.surface,
        primary: ColorTokens.primary,
        onPrimary: ColorTokens.onPrimary,
        error: ColorTokens.expense,
        outline: ColorTokens.border,
      ),
      dividerTheme: const DividerThemeData(
        color: ColorTokens.divider,
        thickness: 1,
        space: 1,
      ),
      textTheme: TextTheme(
        headlineMedium: GoogleFonts.hankenGrotesk(
          fontSize: 24,
          fontWeight: FontWeight.w600,
          color: ColorTokens.textMain,
          letterSpacing: -0.5,
        ),
        titleMedium: GoogleFonts.hankenGrotesk(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: ColorTokens.textMain,
        ),
        bodyLarge: GoogleFonts.hankenGrotesk(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: ColorTokens.textMain,
        ),
        bodyMedium: GoogleFonts.hankenGrotesk(
          fontSize: 13,
          fontWeight: FontWeight.w400,
          color: ColorTokens.textMuted,
        ),
        labelLarge: GoogleFonts.hankenGrotesk(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: ColorTokens.textMuted,
          letterSpacing: 0.5,
        ),
      ),
      cardTheme: const CardThemeData(
        color: ColorTokens.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          side: BorderSide(color: ColorTokens.border, width: 1),
          borderRadius: BorderRadius.all(Radius.circular(8)),
        ),
      ),
    );
  }
}
