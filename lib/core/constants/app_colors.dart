import 'package:flutter/material.dart';

/// FurniFlow AI Brand & Theming Color Tokens
/// Built on the approved six-step walnut palette. Legacy token names are kept
/// so existing screens keep compiling, but their values now map onto the palette.
class AppColors {
  // Approved FurniFlow AI palette (darkest -> lightest)
  static const Color walnut900 = Color(0xFF4A3A34);
  static const Color walnut700 = Color(0xFF77574A);
  static const Color walnut500 = Color(0xFFA8836C);
  static const Color walnut300 = Color(0xFFD0AE92);
  static const Color walnut200 = Color(0xFFEBD7BE);
  static const Color walnut50 = Color(0xFFF9F2E4);
  static const Color walnutSurfaceDark = Color(0xFF604940);

  // Common Accents
  static const Color woodPrimary = walnut700;
  static const Color primary = woodPrimary;
  static const Color success = statusCompleted;
  static const Color error = statusRework;
  static const Color warning = statusPending;
  static const Color woodDark = walnut900;
  static const Color woodLight = walnut200;
  static const Color woodPillLight = walnut200;
  static const Color woodPillDark = walnut700;

  // Status & Priority Colors (light-mode tones, AA on white and tinted fills).
  // Dark-mode counterparts live in [FurniFlowSemanticColors].
  static const Color statusPending = Color(0xFF8A5300); // Amber
  static const Color statusInProgress = Color(0xFF2F5A7A); // Steel Blue
  static const Color statusCompleted = Color(0xFF2E6B45); // Forest Green
  static const Color statusRework = Color(0xFFB3261E); // Brick Red
  static const Color statusDelivered = Color(0xFF5E4A85); // Plum
  static const Color statusCancelled = Color(0xFF6B625C); // Warm Grey

  // Light Palette
  static const Color lightBackground = walnut50;
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightBorder = walnut200;
  static const Color lightTextPrimary = walnut900;
  static const Color lightTextSecondary = walnut700;
  static const Color lightTextMuted = Color(0xFF8C6D5B);
  static const Color lightButtonBg = walnut700;
  static const Color lightButtonFg = Color(0xFFFFFFFF);

  // Dark Palette
  static const Color darkBackground = walnut900;
  static const Color darkSurface = walnutSurfaceDark;
  static const Color darkBorder = walnut700;
  static const Color darkTextPrimary = walnut50;
  static const Color darkTextSecondary = Color(0xFFDEC4AA);
  static const Color darkTextMuted = walnut300;
  static const Color darkButtonBg = walnut200;
  static const Color darkButtonFg = walnut900;

  // Work Centers Badge Accents
  static const Color centerCarpentry = Color(0xFFB45309);
  static const Color centerCnc = Color(0xFF0369A1);
  static const Color centerSanding = Color(0xFF4D7C0F);
  static const Color centerPainting = Color(0xFF9333EA);
  static const Color centerUpholstery = Color(0xFFBE123C);
  static const Color centerAssembly = Color(0xFF0F766E);

  // Approved Navigation Bar Palette Tokens (Light Mode)
  static const Color navLightBackground = walnut50;
  static const Color navLightSurface = Color(0xFFFFFFFF);
  static const Color navLightIndicator = walnut200;
  static const Color navLightActive = walnut900;
  static const Color navLightInactive = walnut700;
  static const Color navLightBorder = walnut300;

  // Approved Navigation Bar Palette Tokens (Dark Mode)
  static const Color navDarkBackground = walnut900;
  static const Color navDarkSurface = walnutSurfaceDark;
  static const Color navDarkIndicator = walnut700;
  static const Color navDarkActive = walnut50;
  static const Color navDarkInactive = walnut300;
  static const Color navDarkBorder = walnut500;
}
