import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Palette §3.1 du cahier des charges — plus chaleureuse que l'app
/// Structure, avec un accent corail dédié aux illustrations.
class AppColors {
  AppColors._();

  static const primary = Color(0xFFB3261E);
  static const primaryDark = Color(0xFF8C1D16);
  static const primaryLight = Color(0xFFF9DEDC);
  static const accent = Color(0xFFFF6B6B);
  static const success = Color(0xFF1E8E3E);
  static const successBg = Color(0xFFE6F4EA);
  static const neutral = Color(0xFF5F6368);
  static const alert = Color(0xFFF9AB00);
  static const alertBg = Color(0xFFFEF7E0);
  static const alertText = Color(0xFF7A5900);
  static const danger = Color(0xFFD93025);
  static const dangerBg = Color(0xFFFCE8E6);
  static const background = Color(0xFFFAFAFA);
  static const surface = Color(0xFFFFFFFF);
  static const border = Color(0xFFE1E3E6);
  static const textPrimary = Color(0xFF1C1B1F);
  static const textSecondary = Color(0xFF5F6368);
  static const textDisabled = Color(0xFF9AA0A6);
}

/// §3.3 — rayons plus doux que l'app Structure (20px sur les cartes
/// principales, contre 16px côté admin).
class AppRadius {
  AppRadius._();

  static const card = 20.0;
  static const control = 16.0;
  static const pill = 24.0;
}

class AppSpacing {
  AppSpacing._();

  static const unit = 8.0;
  static const screenPadding = 20.0;
  static const sectionGap = 24.0;
  static const fieldGap = 16.0;
}

/// Taille minimale de bouton/zone tactile — §3.3 et §7 : jamais en dessous
/// de 56px pour une action principale, jamais en dessous de 48x48 pour une
/// icône seule cliquable.
const double kMinButtonHeight = 56.0;
const double kMinTapTarget = 48.0;

const List<BoxShadow> kCardShadow = [
  BoxShadow(color: Color(0x14000000), blurRadius: 8, offset: Offset(0, 2)),
];

class AppTheme {
  AppTheme._();

  static ThemeData get light {
    final baseTextTheme = GoogleFonts.interTextTheme();

    final textTheme = baseTextTheme.copyWith(
      // Titre d'écran — §3.2
      headlineSmall: GoogleFonts.inter(
        fontSize: 26,
        fontWeight: FontWeight.w700,
        height: 32 / 26,
        color: AppColors.textPrimary,
      ),
      // Titre de carte
      titleLarge: GoogleFonts.inter(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        height: 26 / 20,
        color: AppColors.textPrimary,
      ),
      // Corps de texte — volontairement plus grand que la moyenne (17px)
      bodyLarge: GoogleFonts.inter(
        fontSize: 17,
        fontWeight: FontWeight.w400,
        height: 24 / 17,
        color: AppColors.textPrimary,
      ),
      bodyMedium: GoogleFonts.inter(
        fontSize: 17,
        fontWeight: FontWeight.w400,
        height: 24 / 17,
        color: AppColors.textSecondary,
      ),
      // Texte d'aide / labels
      labelLarge: GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        height: 18 / 14,
        color: AppColors.textSecondary,
      ),
    );

    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: Brightness.light,
      primary: AppColors.primary,
      secondary: AppColors.accent,
      error: AppColors.danger,
      surface: AppColors.surface,
    );

    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: colorScheme,
      textTheme: textTheme,
      fontFamily: GoogleFonts.inter().fontFamily,
      dividerColor: AppColors.border,
      cardTheme: CardThemeData(
        color: AppColors.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.card),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) {
              return AppColors.border;
            }
            if (states.contains(WidgetState.pressed)) {
              return AppColors.primaryDark;
            }
            return AppColors.primary;
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) {
              return AppColors.textDisabled;
            }
            return Colors.white;
          }),
          minimumSize: const WidgetStatePropertyAll(
            Size.fromHeight(kMinButtonHeight),
          ),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.control),
            ),
          ),
          elevation: const WidgetStatePropertyAll(0),
          textStyle: WidgetStatePropertyAll(
            GoogleFonts.inter(fontSize: 17, fontWeight: FontWeight.w600),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: ButtonStyle(
          foregroundColor: const WidgetStatePropertyAll(AppColors.neutral),
          side: const WidgetStatePropertyAll(
            BorderSide(color: AppColors.border, width: 1.5),
          ),
          minimumSize: const WidgetStatePropertyAll(
            Size.fromHeight(kMinButtonHeight),
          ),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.control),
            ),
          ),
          textStyle: WidgetStatePropertyAll(
            GoogleFonts.inter(fontSize: 17, fontWeight: FontWeight.w600),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: ButtonStyle(
          foregroundColor: const WidgetStatePropertyAll(AppColors.primary),
          minimumSize: const WidgetStatePropertyAll(
            Size(kMinTapTarget, kMinTapTarget),
          ),
          textStyle: WidgetStatePropertyAll(
            GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w500),
          ),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(
            Size(kMinTapTarget, kMinTapTarget),
          ),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: const WidgetStatePropertyAll(Colors.white),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return AppColors.success;
          return AppColors.border;
        }),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        labelStyle: GoogleFonts.inter(
          fontSize: 17,
          color: AppColors.textSecondary,
        ),
        hintStyle: GoogleFonts.inter(
          fontSize: 17,
          color: AppColors.textDisabled,
        ),
        errorStyle: GoogleFonts.inter(fontSize: 14, color: AppColors.danger),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.control),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.control),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.control),
          borderSide: const BorderSide(color: AppColors.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.control),
          borderSide: const BorderSide(color: AppColors.danger, width: 2),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.control),
          borderSide: const BorderSide(color: AppColors.danger, width: 2),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.control),
          borderSide: const BorderSide(color: AppColors.border),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.surface,
        selectedColor: AppColors.primary,
        side: const BorderSide(color: AppColors.border),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
        labelStyle: GoogleFonts.inter(
          fontSize: 14,
          color: AppColors.textPrimary,
        ),
        secondaryLabelStyle: GoogleFonts.inter(
          fontSize: 14,
          color: Colors.white,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      ),
    );
  }
}
