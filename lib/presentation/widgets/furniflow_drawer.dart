import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/theme/theme_provider.dart';
import '../navigation/furniflow_navigation_shell.dart';
import '../screens/ai_assistant/ai_chat_assistant_screen.dart';
import '../screens/ai_assistant/ai_insights_screen.dart';
import '../screens/costing/cost_analysis_screen.dart';
import '../screens/quality/quality_checks_screen.dart';
import '../screens/settings/settings_screen.dart';

class FurniFlowDrawer extends StatelessWidget {
  const FurniFlowDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final isDark = context.watch<ThemeProvider>().isDarkMode;

    return Drawer(
      backgroundColor: isDark
          ? AppColors.darkBackground
          : AppColors.lightBackground,
      child: SafeArea(
        child: Column(
          children: [
            // Drawer Header
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: isDark
                        ? AppColors.darkBorder
                        : AppColors.lightBorder,
                  ),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.woodPillDark
                          : AppColors.woodPillLight,
                      borderRadius: BorderRadius.circular(
                        AppDimensions.radiusSm,
                      ),
                    ),
                    child: Icon(
                      Icons.weekend_rounded,
                      size: 28,
                      color: isDark
                          ? AppColors.woodLight
                          : AppColors.woodPrimary,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          loc.text('app_title'),
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: isDark
                                ? AppColors.darkTextPrimary
                                : AppColors.lightTextPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'دمياط & المنصورة (MES / ERP)',
                          style: TextStyle(
                            fontSize: 12,
                            color: isDark
                                ? AppColors.darkTextSecondary
                                : AppColors.lightTextSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // Navigation Links
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 8),
                children: [
                  _drawerItem(
                    context,
                    icon: Icons.dashboard_rounded,
                    title: loc.text('factory_dashboard'),
                    onTap: () {
                      Navigator.of(context).pop();
                      FurniFlowNavigationShell.switchToTab(context, 0);
                    },
                  ),
                  _drawerItem(
                    context,
                    icon: Icons.receipt_long_rounded,
                    title: loc.text('total_orders'),
                    onTap: () {
                      Navigator.of(context).pop();
                      FurniFlowNavigationShell.switchToTab(context, 1);
                    },
                  ),
                  _drawerItem(
                    context,
                    icon: Icons.precision_manufacturing_rounded,
                    title: loc.text('in_production'),
                    onTap: () {
                      Navigator.of(context).pop();
                      FurniFlowNavigationShell.switchToTab(context, 2);
                    },
                  ),
                  _drawerItem(
                    context,
                    icon: Icons.inventory_2_rounded,
                    title: loc.text('inventory_status'),
                    onTap: () {
                      Navigator.of(context).pop();
                      FurniFlowNavigationShell.switchToTab(context, 3);
                    },
                  ),
                  _drawerItem(
                    context,
                    icon: Icons.grid_view_rounded,
                    title: loc.isArabic
                        ? 'كافة الوحدات والخدمات'
                        : 'All Modules & More',
                    onTap: () {
                      Navigator.of(context).pop();
                      FurniFlowNavigationShell.switchToTab(context, 4);
                    },
                  ),
                  const Divider(height: 20),
                  _drawerItem(
                    context,
                    icon: Icons.verified_rounded,
                    title: loc.text('quality_control'),
                    onTap: () {
                      Navigator.of(context).pop();
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const QualityChecksScreen(),
                        ),
                      );
                    },
                  ),
                  _drawerItem(
                    context,
                    icon: Icons.query_stats_rounded,
                    title: loc.text('cost_variance'),
                    onTap: () {
                      Navigator.of(context).pop();
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const CostAnalysisScreen(),
                        ),
                      );
                    },
                  ),
                  _drawerItem(
                    context,
                    icon: Icons.auto_awesome_rounded,
                    title: loc.text('ai_insights'),
                    badgeText: '3',
                    onTap: () {
                      Navigator.of(context).pop();
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const AiInsightsScreen(),
                        ),
                      );
                    },
                  ),
                  _drawerItem(
                    context,
                    icon: Icons.chat_bubble_outline_rounded,
                    title: loc.isArabic
                        ? 'المساعد الذكي للأعمال'
                        : 'AI Business Assistant',
                    badgeText: 'AI',
                    onTap: () {
                      Navigator.of(context).pop();
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const AiChatAssistantScreen(),
                        ),
                      );
                    },
                  ),
                  const Divider(height: 24),
                  _drawerItem(
                    context,
                    icon: Icons.tune_rounded,
                    title: loc.text('settings'),
                    onTap: () {
                      Navigator.of(context).pop();
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const SettingsScreen(),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _drawerItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    String? badgeText,
    required VoidCallback onTap,
  }) {
    final isDark = context.watch<ThemeProvider>().isDarkMode;

    return ListTile(
      leading: Icon(
        icon,
        color: isDark ? AppColors.woodLight : AppColors.woodPrimary,
      ),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: isDark
              ? AppColors.darkTextPrimary
              : AppColors.lightTextPrimary,
        ),
      ),
      trailing: badgeText != null
          ? Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.statusPending,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                badgeText,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            )
          : null,
      onTap: () {
        Navigator.of(context).pop();
        onTap();
      },
    );
  }
}
