import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/localization/locale_provider.dart';
import '../../../core/theme/theme_provider.dart';
import '../../../core/utils/formatters.dart';
import '../../providers/factory_dashboard_provider.dart';
import '../../widgets/furniflow_drawer.dart';
import '../../widgets/status_badge.dart';
import '../orders/create_order_screen.dart';
import '../orders/orders_list_screen.dart';
import '../orders/order_detail_screen.dart';
import '../manufacturing/manufacturing_orders_screen.dart';
import '../inventory/inventory_screen.dart';
import '../ai_assistant/ai_insights_screen.dart';
import '../ai_assistant/ai_chat_assistant_screen.dart';

class FactoryDashboardScreen extends StatefulWidget {
  const FactoryDashboardScreen({super.key});

  @override
  State<FactoryDashboardScreen> createState() => _FactoryDashboardScreenState();
}

class _FactoryDashboardScreenState extends State<FactoryDashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<FactoryDashboardProvider>().loadDashboardData();
    });
  }

  @override
  Widget build(BuildContext context) {
    final dashboard = context.watch<FactoryDashboardProvider>();
    final isDark = context.watch<ThemeProvider>().isDarkMode;
    final isArabic = context.watch<LocaleProvider>().isArabic;
    final loc = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      drawer: const FurniFlowDrawer(),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.woodPrimary,
        foregroundColor: Colors.white,
        elevation: 3,
        icon: const Icon(Icons.chat_bubble_outline_rounded, size: 19),
        label: Text(
          isArabic ? 'المساعد الذكي' : 'AI Assistant',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
        ),
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const AiChatAssistantScreen()),
          );
        },
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => dashboard.loadDashboardData(),
          color: AppColors.woodPrimary,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // -------------------------------------------------------------
                // 1. APPROVED HERO HEADER (Exact layout from reference mockups)
                // -------------------------------------------------------------
                _buildHeroHeader(context, isDark: isDark, isArabic: isArabic, loc: loc),
                const SizedBox(height: 14),

                // -------------------------------------------------------------
                // 2. THE TWO PROMINENT STAT CARDS (In Production & Total Orders)
                // -------------------------------------------------------------
                Row(
                  children: [
                    Expanded(
                      child: _buildApprovedStatCard(
                        title: loc.text('in_production'),
                        value: dashboard.inProductionCount.toString(),
                        isDark: isDark,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const ManufacturingOrdersScreen(),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildApprovedStatCard(
                        title: loc.text('total_orders'),
                        value: dashboard.totalOrdersCount.toString(),
                        isDark: isDark,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const OrdersListScreen(),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // -------------------------------------------------------------
                // 3. APPROVED PRIMARY ACTION BUTTON: "Create New Order +"
                // -------------------------------------------------------------
                _buildApprovedCreateOrderButton(context, isDark: isDark, loc: loc),
                const SizedBox(height: 24),

                // -------------------------------------------------------------
                // 4. QUICK MODULE SHORTCUTS
                // -------------------------------------------------------------
                _buildQuickNavigationRow(context, isDark: isDark, loc: loc),
                const SizedBox(height: 20),

                // -------------------------------------------------------------
                // 5. LIVE FACTORY OPERATIONAL METRICS
                // -------------------------------------------------------------
                _buildSecondaryMetrics(context, dashboard, isDark: isDark, loc: loc),
                const SizedBox(height: 20),

                // -------------------------------------------------------------
                // 6. AI INSIGHT SPOTLIGHT
                // -------------------------------------------------------------
                _buildAiBanner(context, isDark: isDark, isArabic: isArabic, loc: loc),
                const SizedBox(height: 24),

                // -------------------------------------------------------------
                // 7. RECENT PRODUCTION ORDERS LIST
                // -------------------------------------------------------------
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      loc.text('recent_orders'),
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const OrdersListScreen()),
                        );
                      },
                      child: Text(
                        loc.text('view_all'),
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: isDark ? AppColors.woodLight : AppColors.woodPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                if (dashboard.isLoading)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 32),
                    child: Center(
                      child: CircularProgressIndicator(color: AppColors.woodPrimary),
                    ),
                  )
                else if (dashboard.recentOrders.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Center(
                      child: Text(
                        loc.text('no_data'),
                        style: TextStyle(
                          color: isDark
                              ? AppColors.darkTextSecondary
                              : AppColors.lightTextSecondary,
                        ),
                      ),
                    ),
                  )
                else
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: dashboard.recentOrders.length,
                    separatorBuilder: (context, index) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final order = dashboard.recentOrders[index];
                      return _buildOrderListItem(
                        context,
                        order: order,
                        isDark: isDark,
                        isArabic: isArabic,
                        loc: loc,
                      );
                    },
                  ),
                const SizedBox(height: 28),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Top Header faithfully matching sc1.png & sc3.png
  // ---------------------------------------------------------------------------
  Widget _buildHeroHeader(
    BuildContext context, {
    required bool isDark,
    required bool isArabic,
    required AppLocalizations loc,
  }) {
    final themeProvider = context.read<ThemeProvider>();
    final localeProvider = context.read<LocaleProvider>();

    return Row(
      children: [
        // Sofa Icon Pill
        InkWell(
          borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
          onTap: () => Scaffold.of(context).openDrawer(),
          child: Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: isDark ? AppColors.woodPillDark : AppColors.woodPillLight,
              borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
            ),
            child: Icon(
              Icons.weekend_rounded,
              size: 24,
              color: isDark ? AppColors.woodLight : AppColors.woodPrimary,
            ),
          ),
        ),
        const Spacer(),
        // Title on the right side as shown in screenshot
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              loc.text('app_title').toUpperCase(),
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                letterSpacing: 1.2,
                color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              loc.text('factory_dashboard'),
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
              ),
            ),
          ],
        ),
        IconButton(
          tooltip: isArabic ? 'مساعد الأعمال الذكي' : 'AI Business Assistant',
          icon: Icon(
            Icons.chat_bubble_outline_rounded,
            color: isDark ? AppColors.woodLight : AppColors.woodPrimary,
            size: 21,
          ),
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const AiChatAssistantScreen()),
            );
          },
        ),
        // Quick Theme & Locale Menu
        PopupMenuButton<String>(
          icon: Icon(
            Icons.more_vert_rounded,
            color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
          ),
          onSelected: (val) {
            if (val == 'theme') themeProvider.toggleTheme();
            if (val == 'locale') localeProvider.toggleLocale();
          },
          itemBuilder: (ctx) => [
            PopupMenuItem(
              value: 'locale',
              child: Text(localeProvider.isArabic ? 'Switch to English' : 'التحويل للعربية'),
            ),
            PopupMenuItem(
              value: 'theme',
              child: Text(isDark ? 'Light Mode' : 'Dark Mode'),
            ),
          ],
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // The Approved Metric Card
  // ---------------------------------------------------------------------------
  Widget _buildApprovedStatCard({
    required String title,
    required String value,
    required bool isDark,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
      child: Container(
        height: 100,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
          borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
          border: Border.all(
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
            width: AppDimensions.borderWidth,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              textAlign: TextAlign.end,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
              ),
            ),
            Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                fontSize: 34,
                fontWeight: FontWeight.w700,
                height: 1.0,
                color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Approved Primary "Create New Order +" Button
  // ---------------------------------------------------------------------------
  Widget _buildApprovedCreateOrderButton(
    BuildContext context, {
    required bool isDark,
    required AppLocalizations loc,
  }) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: isDark ? AppColors.darkButtonBg : AppColors.lightButtonBg,
        foregroundColor: isDark ? AppColors.darkButtonFg : AppColors.lightButtonFg,
        minimumSize: const Size.fromHeight(56),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
        ),
        elevation: 0,
      ),
      onPressed: () async {
        final result = await Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const CreateOrderScreen()),
        );
        if (result == true && context.mounted) {
          context.read<FactoryDashboardProvider>().loadDashboardData();
        }
      },
      child: Text(
        loc.text('create_new_order'),
        style: TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.2,
          color: isDark ? AppColors.darkButtonFg : AppColors.lightButtonFg,
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Quick Navigation Row
  // ---------------------------------------------------------------------------
  Widget _buildQuickNavigationRow(
    BuildContext context, {
    required bool isDark,
    required AppLocalizations loc,
  }) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _navChip(
            icon: Icons.receipt_long_rounded,
            label: loc.text('total_orders'),
            isDark: isDark,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const OrdersListScreen()),
            ),
          ),
          const SizedBox(width: 8),
          _navChip(
            icon: Icons.precision_manufacturing_rounded,
            label: loc.text('in_production'),
            isDark: isDark,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const ManufacturingOrdersScreen()),
            ),
          ),
          const SizedBox(width: 8),
          _navChip(
            icon: Icons.inventory_2_rounded,
            label: loc.text('timber_inventory'),
            isDark: isDark,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const InventoryScreen()),
            ),
          ),
          const SizedBox(width: 8),
          _navChip(
            icon: Icons.auto_awesome_rounded,
            label: loc.text('ai_insights'),
            isDark: isDark,
            highlight: true,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const AiInsightsScreen()),
            ),
          ),
        ],
      ),
    );
  }

  Widget _navChip({
    required IconData icon,
    required String label,
    required bool isDark,
    bool highlight = false,
    required VoidCallback onTap,
  }) {
    final bgColor = highlight
        ? (isDark ? AppColors.woodLight.withAlpha(40) : AppColors.woodPrimary.withAlpha(20))
        : (isDark ? AppColors.darkSurface : AppColors.lightSurface);
    final borderColor = highlight
        ? (isDark ? AppColors.woodLight : AppColors.woodPrimary)
        : (isDark ? AppColors.darkBorder : AppColors.lightBorder);
    final fgColor = highlight
        ? (isDark ? AppColors.woodLight : AppColors.woodPrimary)
        : (isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
          border: Border.all(color: borderColor),
        ),
        child: Row(
          children: [
            Icon(icon, size: 16, color: fgColor),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: fgColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Secondary Operational Metrics
  // ---------------------------------------------------------------------------
  Widget _buildSecondaryMetrics(
    BuildContext context,
    FactoryDashboardProvider dashboard, {
    required bool isDark,
    required AppLocalizations loc,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
          width: AppDimensions.borderWidth,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            loc.text('production_pipeline'),
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _metricTile(
                title: loc.text('ready_delivery'),
                value: dashboard.readyOrdersCount.toString(),
                color: AppColors.statusCompleted,
                isDark: isDark,
              ),
              _verticalDivider(isDark),
              _metricTile(
                title: loc.text('completed_orders'),
                value: dashboard.deliveredOrdersCount.toString(),
                color: AppColors.statusDelivered,
                isDark: isDark,
              ),
              _verticalDivider(isDark),
              _metricTile(
                title: loc.text('active_work_orders'),
                value: dashboard.activeWorkOrdersCount.toString(),
                color: AppColors.statusInProgress,
                isDark: isDark,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _metricTile({
    required String title,
    required String value,
    required Color color,
    required bool isDark,
  }) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11,
              color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _verticalDivider(bool isDark) {
    return Container(
      height: 32,
      width: 1,
      color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
    );
  }

  // ---------------------------------------------------------------------------
  // AI Spotlight Banner
  // ---------------------------------------------------------------------------
  Widget _buildAiBanner(
    BuildContext context, {
    required bool isDark,
    required bool isArabic,
    required AppLocalizations loc,
  }) {
    return InkWell(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const AiInsightsScreen()),
        );
      },
      borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isDark
              ? AppColors.woodPillDark.withAlpha(90)
              : AppColors.woodPillLight.withAlpha(90),
          borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
          border: Border.all(
            color: isDark ? AppColors.woodLight.withAlpha(50) : AppColors.woodPrimary.withAlpha(50),
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurface : Colors.white,
                borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
              ),
              child: Icon(
                Icons.auto_awesome_rounded,
                color: isDark ? AppColors.woodLight : AppColors.woodPrimary,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    loc.text('ai_timber_optimization'),
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    isArabic
                        ? 'وفر حتى 3,420 ج.م في أمر التشغيل الحالي عبر خوارزمية Nesting القص.'
                        : 'Save up to 3,420 EGP in active batch via smart wood nesting.',
                    style: TextStyle(
                      fontSize: 11,
                      color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios_rounded,
              size: 14,
              color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Order List Item
  // ---------------------------------------------------------------------------
  Widget _buildOrderListItem(
    BuildContext context, {
    required dynamic order,
    required bool isDark,
    required bool isArabic,
    required AppLocalizations loc,
  }) {
    return InkWell(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => OrderDetailScreen(orderId: order.id),
          ),
        );
      },
      borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
          borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
          border: Border.all(
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  order.orderNumber,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: isDark ? AppColors.woodLight : AppColors.woodPrimary,
                  ),
                ),
                StatusBadge(status: order.status, isArabic: isArabic),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              order.customer?.name ?? loc.text('customer'),
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  Formatters.currency(order.totalAmount, isArabic: isArabic),
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                  ),
                ),
                Text(
                  "${loc.text('due_date')}: ${Formatters.date(order.promisedDeliveryDate, isArabic: isArabic)}",
                  style: TextStyle(
                    fontSize: 11,
                    color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
