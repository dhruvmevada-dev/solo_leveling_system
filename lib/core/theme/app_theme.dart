import 'package:material_ui/material_ui.dart';

/// Restrained, modern Solo Leveling palette.
/// Strictly built on neutral dark slates + 3 core accents (+ 1 optional gold highlight).
class AppColors {
  // ── Neutrals (Surfaces & Borders) ─────────────────────────
  static const Color bgDeep = Color(0xFF090B12);
  static const Color bgPrimary = Color(0xFF0C0F18);
  static const Color bgSecondary = Color(0xFF10141F);
  static const Color bgCard = Color(0xFF131826);
  static const Color bgElevated = Color(0xFF1A2033);
  static const Color border = Color(0xFF222A40);
  static const Color borderStrong = Color(0xFF303B5A);

  // ── Text ──────────────────────────────────────────────────
  static const Color textPrimary = Color(0xFFF1F5FF);
  static const Color textSecondary = Color(0xFFA0AEC0);
  static const Color textMuted = Color(0xFF64748B);

  // ── 3 Core Accents ────────────────────────────────────────
  // 1. Primary — Electric System Blue
  static const Color primary = Color(0xFF4F8EF7);
  static const Color primaryDim = Color(0xFF1D4ED8);
  static const Color primarySoft = Color(0x1F4F8EF7);

  // 2. Secondary — Success Emerald
  static const Color success = Color(0xFF22C55E);
  static const Color successSoft = Color(0x1F22C55E);

  // 3. Tertiary — Danger Crimson
  static const Color danger = Color(0xFFEF4444);
  static const Color dangerSoft = Color(0x1FEF4444);

  // 4. Optional Subtle Highlight (Legendary / S-Rank / Pin)
  static const Color gold = Color(0xFFF5B731);
  static const Color goldSoft = Color(0x1FF5B731);

  // ── Distinct Rarity Colors ────────────────────────────────
  static const Color rarityLegendary = Color(0xFFFFD700); // Gold
  static const Color rarityEpic = Color(0xFFA855F7);      // Purple
  static const Color rarityRare = Color(0xFF4F8EF7);      // Blue
  static const Color rarityCommon = Color(0xFF22C55E);    // Green

  // ── Semantic Aliases (keeping codebase consistent) ────────
  static const Color systemBlue = primary;
  static const Color systemBlueDim = primaryDim;
  static const Color systemBlueGlow = primarySoft;
  static const Color xpColor = primary;
  static const Color warning = gold;
  static const Color rankS = gold;
  static const Color rankA = primary;
  static const Color rankB = primary;
  static const Color rankC = success;
  static const Color rankD = danger;
  static const Color rankE = textMuted;
}

class AppTextStyles {
  static const TextStyle systemLabel = TextStyle(
    fontSize: 10.5,
    letterSpacing: 2.4,
    color: AppColors.primary,
    fontWeight: FontWeight.w600,
  );

  static const TextStyle heading1 = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
    letterSpacing: -0.2,
  );

  static const TextStyle heading2 = TextStyle(
    fontSize: 17,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
    letterSpacing: -0.1,
  );

  static const TextStyle cardTitle = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
    height: 1.3,
  );

  static const TextStyle body = TextStyle(
    fontSize: 13.5,
    color: AppColors.textSecondary,
    height: 1.45,
  );

  static const TextStyle caption = TextStyle(
    fontSize: 11.5,
    color: AppColors.textMuted,
    letterSpacing: 0.2,
  );

  static const TextStyle xpLabel = TextStyle(
    fontSize: 12,
    color: AppColors.primary,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.6,
  );
}

class AppTheme {
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.bgDeep,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.primary,
        secondary: AppColors.primary,
        tertiary: AppColors.success,
        surface: AppColors.bgSecondary,
        error: AppColors.danger,
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: AppColors.textPrimary,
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
                ? Colors.white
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
          if (states.contains(WidgetState.selected)) return Colors.white;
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
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.bgDeep,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: AppTextStyles.heading2,
        iconTheme: IconThemeData(color: AppColors.textPrimary, size: 20),
      ),
      cardTheme: CardThemeData(
        color: AppColors.bgCard,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: AppColors.border, width: 1),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.bgSecondary,
        isDense: true,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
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
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.3,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.textPrimary,
          side: const BorderSide(color: AppColors.borderStrong),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.primary,
          textStyle:
              const TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.bgElevated,
        contentTextStyle:
            const TextStyle(color: AppColors.textPrimary, fontSize: 13),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: AppColors.borderStrong),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.bgSecondary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: AppColors.border),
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
