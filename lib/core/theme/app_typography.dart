import 'package:flutter/material.dart';

/// FurniFlow AI type scale.
///
/// Sizes stay at 12sp or larger so Arabic diacritics remain legible, and all
/// styles scale with the system text-size setting. Colors are intentionally
/// omitted: [ThemeData] fills them from the active [ColorScheme].
///
/// No bundled font yet: Arabic falls back to the platform's Arabic system font.
/// To ship Cairo / IBM Plex Sans Arabic, add the TTFs under `fonts:` in
/// pubspec.yaml and set [fontFamily].
class AppTypography {
  static const String? fontFamily = null;

  static const TextTheme textTheme = TextTheme(
    // Page headings
    headlineSmall: TextStyle(
      fontSize: 22,
      fontWeight: FontWeight.w700,
      height: 1.3,
    ),
    // KPI values (see [kpiValue])
    headlineMedium: TextStyle(
      fontSize: 28,
      fontWeight: FontWeight.w700,
      height: 1.15,
    ),
    // Section headings
    titleMedium: TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w700,
      height: 1.35,
    ),
    // Card titles
    titleSmall: TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w600,
      height: 1.4,
    ),
    // Body content
    bodyLarge: TextStyle(fontSize: 16, height: 1.5),
    bodyMedium: TextStyle(fontSize: 14, height: 1.5),
    // Secondary text
    bodySmall: TextStyle(fontSize: 13, height: 1.45),
    // Buttons
    labelLarge: TextStyle(
      fontSize: 15,
      fontWeight: FontWeight.w700,
      letterSpacing: 0.2,
    ),
    // Labels and captions
    labelMedium: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
    labelSmall: TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
  );

  /// Large numeric value for KPI tiles, with tabular figures so counts align.
  static TextStyle kpiValue(BuildContext context) {
    return Theme.of(context).textTheme.headlineMedium!.copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );
  }

  /// Small muted label shown above page titles (e.g. the app name).
  static TextStyle overline(BuildContext context) {
    final theme = Theme.of(context);
    return theme.textTheme.labelMedium!.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
      letterSpacing: 0.8,
    );
  }
}
