import 'package:flutter/material.dart';

/// Central color palette & typography for Krzysztof Nowicki's site.
///
/// Home background is dark grey closer to black, and every colorful variant
/// (red, green, blue, brown) is intentionally dark with white text + 2px black
/// stroke on colorful elements.
class AppColors {
  AppColors._();

  // Base dark grey (closer to black)
  static const Color background = Color(0xFF0E0E11);
  static const Color surface = Color(0xFF15151A);
  static const Color surfaceElevated = Color(0xFF1B1B22);
  static const Color borderSubtle = Color(0xFF2D2D38);
  static const Color borderBright = Color(0xFF474757);

  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFC5C5D2);
  static const Color textMuted = Color(0xFF8C8C9E);

  // Dark colorful variants for sections
  // About me -> Dark Blue
  static const Color blueDark = Color(0xFF113254);
  static const Color blueBorder = Color(0xFF2568AD);
  static const Color blueGlow = Color(0xFF1A4F85);

  // Career -> Dark Brown
  static const Color brownDark = Color(0xFF4A2B13);
  static const Color brownBorder = Color(0xFF9C5E2B);
  static const Color brownGlow = Color(0xFF70411B);

  // Projects -> Dark Red
  static const Color redDark = Color(0xFF54141C);
  static const Color redBorder = Color(0xFFA82B3A);
  static const Color redGlow = Color(0xFF7A1D28);

  // Articles -> Dark Green
  static const Color greenDark = Color(0xFF134224);
  static const Color greenBorder = Color(0xFF28874B);
  static const Color greenGlow = Color(0xFF1B6135);

  // History -> Subtle dark slate glow
  static const Color historyDark = Color(0xFF232633);
  static const Color historyBorder = Color(0xFF525A75);
  static const Color historyGlow = Color(0xFF2F354A);
}

class AppTheme {
  AppTheme._();

  static ThemeData build() {
    const baseTextTheme = TextTheme(
      displaySmall: TextStyle(
        fontSize: 34,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.4,
        color: AppColors.textPrimary,
      ),
      headlineMedium: TextStyle(
        fontSize: 26,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.2,
        color: AppColors.textPrimary,
      ),
      headlineSmall: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
      ),
      titleLarge: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
      ),
      titleMedium: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w500,
        color: AppColors.textPrimary,
      ),
      bodyLarge: TextStyle(
        fontSize: 15,
        height: 1.6,
        color: AppColors.textPrimary,
      ),
      bodyMedium: TextStyle(
        fontSize: 14,
        height: 1.55,
        color: AppColors.textSecondary,
      ),
      labelLarge: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.4,
        color: AppColors.textPrimary,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: Colors.transparent,
      canvasColor: AppColors.background,
      colorScheme: const ColorScheme.dark(
        surface: AppColors.surface,
        primary: AppColors.textPrimary,
        secondary: AppColors.blueBorder,
        onSurface: AppColors.textPrimary,
        onPrimary: AppColors.background,
      ),
      textTheme: baseTextTheme,
      dividerColor: AppColors.borderSubtle,
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: AppColors.surfaceElevated,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.borderBright),
        ),
        textStyle: const TextStyle(color: AppColors.textPrimary, fontSize: 13),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: AppColors.borderBright, width: 1.2),
        ),
      ),
    );
  }
}
