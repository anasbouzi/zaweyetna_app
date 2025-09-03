import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // --- 🎨 Elegant Color Palette ---
  static const Color primaryColor = Color(
    0xFF4A55A2,
  ); // Deep Indigo
  static const Color secondaryColor = Color(
    0xFF7895CB,
  ); // Soft Blue
  static const Color accentColor = Color(
    0xFFA0BFE0,
  ); // Light Sky Blue
  static const Color backgroundColor = Color(
    0xFFF8F9FA,
  ); // Off-white
  static const Color surfaceColor = Color(
    0xFFFFFFFF,
  ); // Pure White for cards
  static const Color textColor = Color(
    0xFF212529,
  ); // Dark Gray for text
  static const Color subtleTextColor = Color(
    0xFF6C757D,
  ); // Lighter gray for hints
  static const Color errorColor = Color(
    0xFFD9534F,
  ); // Soft Red for errors

  // --- 🖌️ Typography using Google Fonts ---
  static final TextTheme _textTheme = TextTheme(
    displayLarge: GoogleFonts.cairo(
      fontSize: 57,
      fontWeight: FontWeight.bold,
      color: textColor,
    ),
    displayMedium: GoogleFonts.cairo(
      fontSize: 45,
      fontWeight: FontWeight.bold,
      color: textColor,
    ),
    displaySmall: GoogleFonts.cairo(
      fontSize: 36,
      fontWeight: FontWeight.bold,
      color: textColor,
    ),

    headlineLarge: GoogleFonts.cairo(
      fontSize: 32,
      fontWeight: FontWeight.w700,
      color: textColor,
    ),
    headlineMedium: GoogleFonts.cairo(
      fontSize: 28,
      fontWeight: FontWeight.w700,
      color: textColor,
    ),
    headlineSmall: GoogleFonts.cairo(
      fontSize: 24,
      fontWeight: FontWeight.w700,
      color: textColor,
    ),

    titleLarge: GoogleFonts.tajawal(
      fontSize: 22,
      fontWeight: FontWeight.w600,
      color: textColor,
    ),
    titleMedium: GoogleFonts.tajawal(
      fontSize: 16,
      fontWeight: FontWeight.w600,
      color: textColor,
    ),
    titleSmall: GoogleFonts.tajawal(
      fontSize: 14,
      fontWeight: FontWeight.w500,
      color: textColor,
    ),

    bodyLarge: GoogleFonts.tajawal(
      fontSize: 16,
      fontWeight: FontWeight.normal,
      color: textColor,
    ),
    bodyMedium: GoogleFonts.tajawal(
      fontSize: 14,
      fontWeight: FontWeight.normal,
      color: textColor,
    ),
    bodySmall: GoogleFonts.tajawal(
      fontSize: 12,
      fontWeight: FontWeight.normal,
      color: subtleTextColor,
    ),

    labelLarge: GoogleFonts.tajawal(
      fontSize: 14,
      fontWeight: FontWeight.w600,
      color: surfaceColor,
    ),
    labelMedium: GoogleFonts.tajawal(
      fontSize: 12,
      fontWeight: FontWeight.w500,
      color: textColor,
    ),
    labelSmall: GoogleFonts.tajawal(
      fontSize: 11,
      fontWeight: FontWeight.w500,
      color: subtleTextColor,
    ),
  );

  // --- 💡 Main App Theme ---
  static ThemeData get lightTheme {
    return ThemeData(
      primaryColor: primaryColor,
      scaffoldBackgroundColor: backgroundColor,
      colorScheme: const ColorScheme(
        brightness: Brightness.light,
        primary: primaryColor,
        onPrimary: surfaceColor,
        secondary: secondaryColor,
        onSecondary: surfaceColor,
        error: errorColor,
        onError: surfaceColor,
        surface: surfaceColor,
        onSurface: textColor,
      ),
      textTheme: _textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: primaryColor,
        foregroundColor: surfaceColor,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: _textTheme.titleLarge?.copyWith(
          color: surfaceColor,
        ),
        iconTheme: const IconThemeData(color: surfaceColor),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: surfaceColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: 24,
            vertical: 14,
          ),
          textStyle: _textTheme.labelLarge,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceColor,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 16,
        ),
        hintStyle: _textTheme.bodyMedium?.copyWith(
          color: subtleTextColor,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: primaryColor,
            width: 2,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: errorColor,
            width: 1.5,
          ),
        ),
      ),
      cardTheme: CardTheme(
        elevation: 2,
        shadowColor: Colors.black.withOpacity(0.05),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        margin: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 8,
        ),
      ),
      floatingActionButtonTheme:
          const FloatingActionButtonThemeData(
            backgroundColor: primaryColor,
            foregroundColor: surfaceColor,
          ),
      bottomNavigationBarTheme:
          const BottomNavigationBarThemeData(
            backgroundColor: surfaceColor,
            selectedItemColor: primaryColor,
            unselectedItemColor: subtleTextColor,
            elevation: 5,
          ),
    );
  }
}
