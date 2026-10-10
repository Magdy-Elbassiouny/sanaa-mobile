import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import 'furniflow_navigation_item.dart';
import 'navigation_destinations.dart';

/// Modern floating Bottom Navigation Bar matching the artisanal furniture and ERP identity.
class FurniFlowNavigationBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onItemSelected;
  final bool isDark;
  final bool isArabic;

  const FurniFlowNavigationBar({
    super.key,
    required this.currentIndex,
    required this.onItemSelected,
    required this.isDark,
    required this.isArabic,
  });

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;
    final surfaceColor = isDark
        ? AppColors.navDarkSurface
        : AppColors.navLightSurface;
    final borderColor = isDark
        ? AppColors.navDarkBorder
        : AppColors.navLightBorder;
    final shadowColor = isDark
        ? Colors.black.withAlpha(90)
        : const Color(0xFF4A3A34).withAlpha(22);

    return Container(
      margin: EdgeInsets.only(
        left: 14,
        right: 14,
        bottom: math.max(10.0, bottomInset > 0 ? bottomInset : 10.0),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: borderColor, width: 1.0),
        boxShadow: [
          BoxShadow(
            color: shadowColor,
            blurRadius: 18,
            offset: const Offset(0, 6),
            spreadRadius: 1,
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(NavigationDestinations.items.length, (index) {
          final dest = NavigationDestinations.items[index];
          return FurniFlowNavigationItem(
            destination: dest,
            isSelected: currentIndex == index,
            isDark: isDark,
            isArabic: isArabic,
            onTap: () => onItemSelected(index),
          );
        }),
      ),
    );
  }
}
