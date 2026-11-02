import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

/// Semantic status colors that Material 3's [ColorScheme] does not cover.
/// Each foreground color meets WCAG AA (4.5:1) on both the card surface and
/// its matching container fill, in light and dark mode.
@immutable
class FurniFlowSemanticColors extends ThemeExtension<FurniFlowSemanticColors> {
  final Color success;
  final Color successContainer;
  final Color warning;
  final Color warningContainer;
  final Color danger;
  final Color dangerContainer;
  final Color info;
  final Color infoContainer;
  final Color delivered;
  final Color deliveredContainer;
  final Color neutral;
  final Color neutralContainer;

  Color get error => danger;
  Color get errorContainer => dangerContainer;

  const FurniFlowSemanticColors({
    required this.success,
    required this.successContainer,
    required this.warning,
    required this.warningContainer,
    required this.danger,
    required this.dangerContainer,
    required this.info,
    required this.infoContainer,
    required this.delivered,
    required this.deliveredContainer,
    required this.neutral,
    required this.neutralContainer,
  });

  static const light = FurniFlowSemanticColors(
    success: AppColors.statusCompleted,
    successContainer: Color(0xFFE3F1E6),
    warning: AppColors.statusPending,
    warningContainer: Color(0xFFFBEBCF),
    danger: AppColors.statusRework,
    dangerContainer: Color(0xFFF9DEDC),
    info: AppColors.statusInProgress,
    infoContainer: Color(0xFFE1ECF4),
    delivered: AppColors.statusDelivered,
    deliveredContainer: Color(0xFFECE6F4),
    neutral: AppColors.statusCancelled,
    neutralContainer: Color(0xFFEDE8E3),
  );

  static const dark = FurniFlowSemanticColors(
    success: Color(0xFF9ED9B0),
    successContainer: Color(0xFF2F4A37),
    warning: Color(0xFFF4C77A),
    warningContainer: Color(0xFF5A4220),
    danger: Color(0xFFF2B8B5),
    dangerContainer: Color(0xFF6E2A26),
    info: Color(0xFFA9CBE6),
    infoContainer: Color(0xFF33475A),
    delivered: Color(0xFFCDBDEB),
    deliveredContainer: Color(0xFF4A3F5C),
    neutral: Color(0xFFD9CFC6),
    neutralContainer: Color(0xFF55473F),
  );

  /// Falls back to the light set when a theme was built without the extension.
  static FurniFlowSemanticColors of(BuildContext context) {
    final theme = Theme.of(context);
    return theme.extension<FurniFlowSemanticColors>() ??
        (theme.brightness == Brightness.dark ? dark : light);
  }

  @override
  FurniFlowSemanticColors copyWith({
    Color? success,
    Color? successContainer,
    Color? warning,
    Color? warningContainer,
    Color? danger,
    Color? dangerContainer,
    Color? info,
    Color? infoContainer,
    Color? delivered,
    Color? deliveredContainer,
    Color? neutral,
    Color? neutralContainer,
  }) {
    return FurniFlowSemanticColors(
      success: success ?? this.success,
      successContainer: successContainer ?? this.successContainer,
      warning: warning ?? this.warning,
      warningContainer: warningContainer ?? this.warningContainer,
      danger: danger ?? this.danger,
      dangerContainer: dangerContainer ?? this.dangerContainer,
      info: info ?? this.info,
      infoContainer: infoContainer ?? this.infoContainer,
      delivered: delivered ?? this.delivered,
      deliveredContainer: deliveredContainer ?? this.deliveredContainer,
      neutral: neutral ?? this.neutral,
      neutralContainer: neutralContainer ?? this.neutralContainer,
    );
  }

  @override
  FurniFlowSemanticColors lerp(
    ThemeExtension<FurniFlowSemanticColors>? other,
    double t,
  ) {
    if (other is! FurniFlowSemanticColors) return this;
    return FurniFlowSemanticColors(
      success: Color.lerp(success, other.success, t)!,
      successContainer: Color.lerp(
        successContainer,
        other.successContainer,
        t,
      )!,
      warning: Color.lerp(warning, other.warning, t)!,
      warningContainer: Color.lerp(
        warningContainer,
        other.warningContainer,
        t,
      )!,
      danger: Color.lerp(danger, other.danger, t)!,
      dangerContainer: Color.lerp(dangerContainer, other.dangerContainer, t)!,
      info: Color.lerp(info, other.info, t)!,
      infoContainer: Color.lerp(infoContainer, other.infoContainer, t)!,
      delivered: Color.lerp(delivered, other.delivered, t)!,
      deliveredContainer: Color.lerp(
        deliveredContainer,
        other.deliveredContainer,
        t,
      )!,
      neutral: Color.lerp(neutral, other.neutral, t)!,
      neutralContainer: Color.lerp(
        neutralContainer,
        other.neutralContainer,
        t,
      )!,
    );
  }
}
