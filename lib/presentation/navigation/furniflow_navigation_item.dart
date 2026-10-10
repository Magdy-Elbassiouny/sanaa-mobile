import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import 'navigation_destinations.dart';

/// Individual item widget with a modern floating pill-shaped active indicator.
class FurniFlowNavigationItem extends StatelessWidget {
  final NavigationDestinationConfig destination;
  final bool isSelected;
  final bool isDark;
  final bool isArabic;
  final VoidCallback onTap;

  const FurniFlowNavigationItem({
    super.key,
    required this.destination,
    required this.isSelected,
    required this.isDark,
    required this.isArabic,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final activeColor = isDark
        ? AppColors.navDarkActive
        : AppColors.navLightActive;
    final inactiveColor = isDark
        ? AppColors.navDarkInactive
        : AppColors.navLightInactive;
    final indicatorColor = isDark
        ? AppColors.navDarkIndicator
        : AppColors.navLightIndicator;
    final label = destination.getLocalizedLabel(isArabic);

    final mediaQuery = MediaQuery.of(context);
    final textScale = mediaQuery.textScaler.clamp(
      minScaleFactor: 0.85,
      maxScaleFactor: 1.3,
    );

    return Expanded(
      child: Semantics(
        button: true,
        selected: isSelected,
        label: label,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(20),
            splashColor: activeColor.withAlpha(25),
            highlightColor: activeColor.withAlpha(15),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Animated pill-shaped active indicator behind the icon
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutCubic,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected ? indicatorColor : Colors.transparent,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: AnimatedScale(
                      scale: isSelected ? 1.08 : 1.0,
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOutCubic,
                      child: Icon(
                        destination.icon,
                        size: 22,
                        color: isSelected ? activeColor : inactiveColor,
                      ),
                    ),
                  ),
                  const SizedBox(height: 3),
                  // Animated Label
                  AnimatedDefaultTextStyle(
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeInOut,
                    style: TextStyle(
                      fontFamily: isArabic ? 'Cairo' : null,
                      fontSize: 10.5,
                      fontWeight: isSelected
                          ? FontWeight.w700
                          : FontWeight.w500,
                      color: isSelected ? activeColor : inactiveColor,
                      letterSpacing: isArabic ? 0.0 : 0.2,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    child: MediaQuery(
                      data: mediaQuery.copyWith(textScaler: textScale),
                      child: Text(label),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
