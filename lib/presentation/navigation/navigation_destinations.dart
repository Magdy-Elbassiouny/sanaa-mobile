import 'package:flutter/material.dart';

/// The five primary destinations of the FurniFlow AI application shell.
enum FurniFlowTab { home, orders, production, inventory, more }

/// Metadata configuration for a navigation item in the bottom bar or rail.
class NavigationDestinationConfig {
  final FurniFlowTab tab;
  final IconData icon;
  final String labelKey;
  final String labelEn;
  final String labelAr;

  const NavigationDestinationConfig({
    required this.tab,
    required this.icon,
    required this.labelKey,
    required this.labelEn,
    required this.labelAr,
  });

  String getLocalizedLabel(bool isArabic) => isArabic ? labelAr : labelEn;
}

class NavigationDestinations {
  static const List<NavigationDestinationConfig> items = [
    NavigationDestinationConfig(
      tab: FurniFlowTab.home,
      icon: Icons.dashboard_rounded,
      labelKey: 'factory_dashboard',
      labelEn: 'Home',
      labelAr: 'الرئيسية',
    ),
    NavigationDestinationConfig(
      tab: FurniFlowTab.orders,
      icon: Icons.receipt_long_rounded,
      labelKey: 'total_orders',
      labelEn: 'Orders',
      labelAr: 'الطلبات',
    ),
    NavigationDestinationConfig(
      tab: FurniFlowTab.production,
      icon: Icons.precision_manufacturing_rounded,
      labelKey: 'in_production',
      labelEn: 'Production',
      labelAr: 'التشغيل',
    ),
    NavigationDestinationConfig(
      tab: FurniFlowTab.inventory,
      icon: Icons.inventory_2_rounded,
      labelKey: 'inventory_status',
      labelEn: 'Inventory',
      labelAr: 'المخازن',
    ),
    NavigationDestinationConfig(
      tab: FurniFlowTab.more,
      icon: Icons.grid_view_rounded,
      labelKey: 'more_modules',
      labelEn: 'More',
      labelAr: 'المزيد',
    ),
  ];
}
