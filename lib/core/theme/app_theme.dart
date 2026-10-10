import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_dimensions.dart';
import 'app_typography.dart';
import 'furniflow_semantic_colors.dart';

class AppTheme {
  static const ColorScheme lightColorScheme = ColorScheme(
    brightness: Brightness.light,
    primary: AppColors.walnut700,
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: AppColors.walnut200,
    onPrimaryContainer: AppColors.walnut900,
    secondary: AppColors.walnut900,
    onSecondary: AppColors.walnut50,
    secondaryContainer: AppColors.walnut300,
    onSecondaryContainer: AppColors.walnut900,
    tertiary: AppColors.walnut500,
    onTertiary: AppColors.walnut900,
    tertiaryContainer: AppColors.walnut50,
    onTertiaryContainer: AppColors.walnut900,
    error: AppColors.statusRework,
    onError: Color(0xFFFFFFFF),
    errorContainer: Color(0xFFF9DEDC),
    onErrorContainer: Color(0xFF8C1D18),
    surface: AppColors.lightSurface,
    onSurface: AppColors.lightTextPrimary,
    onSurfaceVariant: AppColors.lightTextSecondary,
    surfaceContainerLowest: Color(0xFFFFFFFF),
    surfaceContainerLow: Color(0xFFFCF8F1),
    surfaceContainer: AppColors.walnut50,
    surfaceContainerHigh: Color(0xFFF3E8D6),
    surfaceContainerHighest: AppColors.walnut200,
    outline: AppColors.walnut500,
    outlineVariant: AppColors.lightBorder,
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
    inverseSurface: AppColors.walnut900,
    onInverseSurface: AppColors.walnut50,
    inversePrimary: AppColors.walnut200,
    surfaceTint: AppColors.walnut700,
  );

  static const ColorScheme darkColorScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: AppColors.walnut200,
    onPrimary: AppColors.walnut900,
    primaryContainer: AppColors.walnut700,
    onPrimaryContainer: AppColors.walnut50,
    secondary: AppColors.walnut300,
    onSecondary: AppColors.walnut900,
    secondaryContainer: AppColors.walnut700,
    onSecondaryContainer: AppColors.walnut50,
    tertiary: AppColors.walnut500,
    onTertiary: AppColors.walnut50,
    tertiaryContainer: AppColors.walnut700,
    onTertiaryContainer: AppColors.walnut50,
    error: Color(0xFFF2B8B5),
    onError: Color(0xFF601410),
    errorContainer: Color(0xFF8C1D18),
    onErrorContainer: Color(0xFFF9DEDC),
    surface: AppColors.darkSurface,
    onSurface: AppColors.darkTextPrimary,
    onSurfaceVariant: AppColors.darkTextSecondary,
    surfaceContainerLowest: Color(0xFF3E302A),
    surfaceContainerLow: AppColors.walnut900,
    surfaceContainer: Color(0xFF55413A),
    surfaceContainerHigh: AppColors.darkSurface,
    surfaceContainerHighest: Color(0xFF6B5249),
    outline: AppColors.walnut500,
    outlineVariant: AppColors.darkBorder,
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
    inverseSurface: AppColors.walnut50,
    onInverseSurface: AppColors.walnut900,
    inversePrimary: AppColors.walnut700,
    surfaceTint: AppColors.walnut200,
  );

  static ThemeData get lightTheme => _build(
    lightColorScheme,
    background: AppColors.lightBackground,
    semantic: FurniFlowSemanticColors.light,
  );

  static ThemeData get darkTheme => _build(
    darkColorScheme,
    background: AppColors.darkBackground,
    semantic: FurniFlowSemanticColors.dark,
  );

  static ThemeData _build(
    ColorScheme scheme, {
    required Color background,
    required FurniFlowSemanticColors semantic,
  }) {
    final smallRadius = BorderRadius.circular(AppDimensions.radiusSm);
    // 48dp minimum height for primary controls (Material touch-target rule).
    const minButtonSize = Size(64, 48);

    return ThemeData(
      useMaterial3: true,
      brightness: scheme.brightness,
      colorScheme: scheme,
      fontFamily: AppTypography.fontFamily,
      textTheme: AppTypography.textTheme,
      scaffoldBackgroundColor: background,
      extensions: [semantic],
      cardTheme: CardThemeData(
        color: scheme.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
          side: BorderSide(
            color: scheme.outlineVariant,
            width: AppDimensions.borderWidth,
          ),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          elevation: 0,
          minimumSize: minButtonSize,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: smallRadius),
          textStyle: AppTypography.textTheme.labelLarge,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: minButtonSize,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: smallRadius),
          textStyle: AppTypography.textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: scheme.onSurface,
          minimumSize: minButtonSize,
          side: BorderSide(color: scheme.outline),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: smallRadius),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: scheme.primary,
          minimumSize: const Size(48, 48),
          textStyle: AppTypography.textTheme.labelLarge,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: smallRadius,
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: smallRadius,
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: smallRadius,
          borderSide: BorderSide(color: scheme.primary, width: 1.5),
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        iconTheme: IconThemeData(color: scheme.onSurface),
        titleTextStyle: AppTypography.textTheme.headlineSmall!.copyWith(
          color: scheme.onSurface,
          fontSize: 20,
        ),
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant,
        thickness: 1,
        space: 1,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: scheme.primary),
      popupMenuTheme: PopupMenuThemeData(
        color: scheme.surface,
        textStyle: AppTypography.textTheme.bodyMedium!.copyWith(
          color: scheme.onSurface,
        ),
      ),
    );
  }
}
