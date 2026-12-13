import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Bluish Flames Ifrit Spirit Dark Theme.
/// Deep obsidian-navy surfaces with electric cyan-blue flame accents,
/// subtle cobalt gradients, and clean, readable geometric typography.
class AppColors {
  // ── Deep Abyssal Backgrounds ──────────────────────────────
  static const Color bgDeep = Color(0xFF070B13);
  static const Color bgPrimary = Color(0xFF0A101C);
  static const Color bgSecondary = Color(0xFF0D1423);
  static const Color bgCard = Color(0xFF101829);
  static const Color bgElevated = Color(0xFF162036);

  // ── Borders & Dividers ────────────────────────────────────
  static const Color border = Color(0xFF1B263D);
  static const Color borderStrong = Color(0xFF263554);
  static const Color borderGlow = Color(0x3338BDF8);

  // ── Text ──────────────────────────────────────────────────
  static const Color textPrimary = Color(0xFFF3F7FF);
  static const Color textSecondary = Color(0xFF9FB2D1);
  static const Color textMuted = Color(0xFF5D7296);

  // ── Ifrit Bluish Flame Accents ───────────────────────────
  static const Color primary = Color(0xFF38BDF8);     // Electric Cyan Flame
  static const Color primaryDeep = Color(0xFF2563EB); // Cobalt Core Flame
  static const Color primaryBright = Color(0xFF7DD3FC); // White-hot Cyan Tip
  static const Color primaryDim = Color(0xFF1D4ED8);
  static const Color primarySoft = Color(0x2238BDF8);

  // ── Semantic Status ───────────────────────────────────────
  static const Color success = Color(0xFF22C55E);
  static const Color successSoft = Color(0x1F22C55E);
  static const Color danger = Color(0xFFEF4444);
  static const Color dangerSoft = Color(0x1FEF4444);
  static const Color gold = Color(0xFFF5B731);
  static const Color goldSoft = Color(0x1FF5B731);

  // ── Distinct Rarity Colors ────────────────────────────────
  static const Color rarityLegendary = Color(0xFFFFD700);
  static const Color rarityEpic = Color(0xFFA855F7);
  static const Color rarityRare = Color(0xFF38BDF8);
  static const Color rarityCommon = Color(0xFF22C55E);

  // ── Aliases ───────────────────────────────────────────────
  static const Color systemBlue = primary;
  static const Color systemBlueDim = primaryDim;
  static const Color systemBlueGlow = primarySoft;
  static const Color xpColor = primary;
  static const Color warning = gold;
  static const Color rankS = gold;
  static const Color rankA = primary;
  static const Color rankB = primaryDeep;
  static const Color rankC = success;
  static const Color rankD = danger;
  static const Color rankE = textMuted;

  // ── Gradients ─────────────────────────────────────────────
  static const LinearGradient flameGradient = LinearGradient(
    colors: [primaryDeep, primary],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  static const LinearGradient xpGradient = LinearGradient(
    colors: [primaryDeep, primary, primaryBright],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );
}

class AppTextStyles {
  static TextStyle get systemLabel => GoogleFonts.spaceGrotesk(
        fontSize: 10.5,
        letterSpacing: 2.2,
        color: AppColors.primary,
        fontWeight: FontWeight.w700,
      );

  static TextStyle get heading1 => GoogleFonts.spaceGrotesk(
        fontSize: 25,
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
        letterSpacing: -0.5,
        height: 1.15,
      );

  static TextStyle get heading2 => GoogleFonts.spaceGrotesk(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
        letterSpacing: -0.2,
      );

  static TextStyle get cardTitle => GoogleFonts.plusJakartaSans(
        fontSize: 14.5,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
        letterSpacing: -0.1,
        height: 1.3,
      );

  static TextStyle get body => GoogleFonts.plusJakartaSans(
        fontSize: 13.5,
        color: AppColors.textSecondary,
        height: 1.45,
      );

  static TextStyle get caption => GoogleFonts.plusJakartaSans(
        fontSize: 11.5,
        color: AppColors.textMuted,
        letterSpacing: 0.1,
      );

  static TextStyle get xpLabel => GoogleFonts.spaceGrotesk(
        fontSize: 12,
        color: AppColors.primary,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.3,
      );
}

class AppTheme {
  static ThemeData get darkTheme {
    final base = ThemeData.dark(useMaterial3: true);
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.bgDeep,
      textTheme: GoogleFonts.plusJakartaSansTextTheme(base.textTheme).apply(
        bodyColor: AppColors.textPrimary,
        displayColor: AppColors.textPrimary,
      ),
      colorScheme: const ColorScheme.dark(
        primary: AppColors.primary,
        secondary: AppColors.primaryDeep,
        tertiary: AppColors.success,
        surface: AppColors.bgSecondary,
        error: AppColors.danger,
        onPrimary: Color(0xFF04111F),
        onSecondary: Colors.white,
        onSurface: AppColors.textPrimary,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: AppTextStyles.heading2,
        iconTheme: const IconThemeData(color: AppColors.textPrimary, size: 20),
      ),
      cardTheme: CardThemeData(
        color: AppColors.bgCard,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: AppColors.border, width: 1),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.bgSecondary,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.4),
        ),
        labelStyle: const TextStyle(color: AppColors.textMuted, fontSize: 13),
        hintStyle: const TextStyle(color: AppColors.textMuted, fontSize: 13),
        prefixIconColor: AppColors.textMuted,
        suffixIconColor: AppColors.textMuted,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: const Color(0xFF04111F),
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.2,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.textPrimary,
          side: const BorderSide(color: AppColors.borderStrong),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.primary,
          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return Colors.white;
          return AppColors.textMuted;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return AppColors.primary;
          return AppColors.bgElevated;
        }),
        trackOutlineColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return AppColors.primary;
          return AppColors.borderStrong;
        }),
      ),
      chipTheme: const ChipThemeData(
        showCheckmark: false,
        surfaceTintColor: Colors.transparent,
        pressElevation: 0,
        elevation: 0,
        shadowColor: Colors.transparent,
        selectedShadowColor: Colors.transparent,
        backgroundColor: AppColors.bgCard,
        selectedColor: AppColors.primarySoft,
        padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        shape: StadiumBorder(),
      ),
      timePickerTheme: TimePickerThemeData(
        backgroundColor: AppColors.bgSecondary,
        hourMinuteColor: WidgetStateColor.resolveWith((states) =>
            states.contains(WidgetState.selected)
                ? AppColors.primarySoft
                : AppColors.bgElevated),
        hourMinuteTextColor: WidgetStateColor.resolveWith((states) =>
            states.contains(WidgetState.selected)
                ? AppColors.primary
                : AppColors.textPrimary),
        dayPeriodColor: WidgetStateColor.resolveWith((states) =>
            states.contains(WidgetState.selected)
                ? AppColors.primarySoft
                : AppColors.bgElevated),
        dayPeriodTextColor: WidgetStateColor.resolveWith((states) =>
            states.contains(WidgetState.selected)
                ? AppColors.primary
                : AppColors.textSecondary),
        dayPeriodBorderSide: const BorderSide(color: AppColors.borderStrong),
        dialBackgroundColor: AppColors.bgElevated,
        dialHandColor: AppColors.primary,
        dialTextColor: WidgetStateColor.resolveWith((states) =>
            states.contains(WidgetState.selected)
                ? const Color(0xFF04111F)
                : AppColors.textPrimary),
        entryModeIconColor: AppColors.primary,
        helpTextStyle: AppTextStyles.systemLabel,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.border),
        ),
      ),
      datePickerTheme: DatePickerThemeData(
        backgroundColor: AppColors.bgSecondary,
        headerBackgroundColor: AppColors.bgPrimary,
        headerForegroundColor: AppColors.textPrimary,
        todayBorder: const BorderSide(color: AppColors.primary),
        todayForegroundColor: WidgetStateProperty.all(AppColors.primary),
        dayForegroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const Color(0xFF04111F);
          }
          if (states.contains(WidgetState.disabled)) return AppColors.textMuted;
          return AppColors.textPrimary;
        }),
        dayBackgroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return AppColors.primary;
          return Colors.transparent;
        }),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.border),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.bgElevated,
        contentTextStyle: const TextStyle(color: AppColors.textPrimary, fontSize: 13),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: AppColors.borderGlow),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.bgSecondary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.borderStrong),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.border,
        thickness: 1,
        space: 1,
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.iOS: FadeUpwardsPageTransitionsBuilder(),
        },
      ),
    );
  }
}
