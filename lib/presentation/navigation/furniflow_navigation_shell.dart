import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';
import '../../core/localization/locale_provider.dart';
import '../../core/theme/theme_provider.dart';
import '../screens/dashboard/factory_dashboard_screen.dart';
import '../screens/inventory/inventory_screen.dart';
import '../screens/manufacturing/manufacturing_orders_screen.dart';
import '../screens/more/more_screen.dart';
import '../screens/orders/orders_list_screen.dart';
import 'furniflow_navigation_bar.dart';
import 'navigation_destinations.dart';

/// The root application navigation shell hosting the 5 primary tabs with IndexedStack.
/// Preserves state, scroll position, and provides a floating bottom navigation bar
/// for phone screens and an ergonomic NavigationRail on wider tablet displays.
class FurniFlowNavigationShell extends StatefulWidget {
  final int initialIndex;

  const FurniFlowNavigationShell({super.key, this.initialIndex = 0});

  /// Allows child widgets or drawers to switch the active tab programmatically.
  static void switchToTab(BuildContext context, int index) {
    final state =
        context is StatefulElement &&
            context.state is _FurniFlowNavigationShellState
        ? context.state as _FurniFlowNavigationShellState
        : context.findAncestorStateOfType<_FurniFlowNavigationShellState>();
    state?.setIndex(index);
  }

  @override
  State<FurniFlowNavigationShell> createState() =>
      _FurniFlowNavigationShellState();
}

class _FurniFlowNavigationShellState extends State<FurniFlowNavigationShell> {
  late int _currentIndex;
  final Set<int> _activatedTabs = {};

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex.clamp(0, 4);
    _activatedTabs.add(_currentIndex);
  }

  void setIndex(int index) {
    if (index >= 0 && index < 5 && index != _currentIndex) {
      setState(() {
        _currentIndex = index;
        _activatedTabs.add(index);
      });
    }
  }

  final Map<int, Widget> _cachedScreens = {};

  Widget _buildScreen(int index) {
    if (!_activatedTabs.contains(index)) {
      return const SizedBox.shrink();
    }
    return _cachedScreens.putIfAbsent(index, () {
      switch (index) {
        case 0:
          return const FactoryDashboardScreen(
            key: PageStorageKey('tab_dashboard'),
          );
        case 1:
          return const OrdersListScreen(
            key: PageStorageKey('tab_orders'),
            showBackButton: false,
          );
        case 2:
          return const ManufacturingOrdersScreen(
            key: PageStorageKey('tab_manufacturing'),
            showBackButton: false,
          );
        case 3:
          return const InventoryScreen(
            key: PageStorageKey('tab_inventory'),
            showBackButton: false,
          );
        case 4:
          return const MoreScreen(key: PageStorageKey('tab_more'));
        default:
          return const SizedBox.shrink();
      }
    });
  }

  List<Widget> get _screens => List.generate(5, _buildScreen);

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeProvider>().isDarkMode;
    final isArabic = context.watch<LocaleProvider>().isArabic;
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth >= 640;

    return PopScope(
      canPop: _currentIndex == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        if (_currentIndex != 0) {
          setState(() => _currentIndex = 0);
        }
      },
      child: Scaffold(
        backgroundColor: isDark
            ? AppColors.darkBackground
            : AppColors.lightBackground,
        body: isTablet
            ? _buildTabletLayout(context, isDark: isDark, isArabic: isArabic)
            : _buildMobileLayout(context, isDark: isDark, isArabic: isArabic),
      ),
    );
  }

  /// Mobile layout with full-bleed IndexedStack and floating Bottom Navigation Bar.
  Widget _buildMobileLayout(
    BuildContext context, {
    required bool isDark,
    required bool isArabic,
  }) {
    return Stack(
      children: [
        IndexedStack(index: _currentIndex, children: _screens),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: FurniFlowNavigationBar(
            currentIndex: _currentIndex,
            onItemSelected: setIndex,
            isDark: isDark,
            isArabic: isArabic,
          ),
        ),
      ],
    );
  }

  /// Tablet layout with a brand-consistent NavigationRail on the leading edge.
  Widget _buildTabletLayout(
    BuildContext context, {
    required bool isDark,
    required bool isArabic,
  }) {
    final railSurface = isDark
        ? AppColors.navDarkSurface
        : AppColors.navLightSurface;
    final railBorder = isDark
        ? AppColors.navDarkBorder
        : AppColors.navLightBorder;
    final activeColor = isDark
        ? AppColors.navDarkActive
        : AppColors.navLightActive;
    final inactiveColor = isDark
        ? AppColors.navDarkInactive
        : AppColors.navLightInactive;
    final indicatorColor = isDark
        ? AppColors.navDarkIndicator
        : AppColors.navLightIndicator;

    return Row(
      children: [
        Container(
          width: 92,
          decoration: BoxDecoration(
            color: railSurface,
            border: Border(
              right: isArabic
                  ? BorderSide.none
                  : BorderSide(color: railBorder, width: 1),
              left: isArabic
                  ? BorderSide(color: railBorder, width: 1)
                  : BorderSide.none,
            ),
          ),
          child: SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 12),
                // Brand Emblem Header
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppColors.woodPillDark
                        : AppColors.woodPillLight,
                    borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                  ),
                  child: Icon(
                    Icons.weekend_rounded,
                    size: 24,
                    color: isDark ? AppColors.woodLight : AppColors.woodPrimary,
                  ),
                ),
                const SizedBox(height: 24),
                // Navigation items
                Expanded(
                  child: ListView.separated(
                    itemCount: NavigationDestinations.items.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final item = NavigationDestinations.items[index];
                      final isSelected = _currentIndex == index;
                      final label = item.getLocalizedLabel(isArabic);

                      return InkWell(
                        onTap: () => setIndex(index),
                        borderRadius: BorderRadius.circular(16),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 220),
                                curve: Curves.easeOutCubic,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? indicatorColor
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Icon(
                                  item.icon,
                                  size: 24,
                                  color: isSelected
                                      ? activeColor
                                      : inactiveColor,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                label,
                                style: TextStyle(
                                  fontFamily: isArabic ? 'Cairo' : null,
                                  fontSize: 11,
                                  fontWeight: isSelected
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: isSelected
                                      ? activeColor
                                      : inactiveColor,
                                ),
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        ),
        Expanded(
          child: IndexedStack(index: _currentIndex, children: _screens),
        ),
      ],
    );
  }
}
