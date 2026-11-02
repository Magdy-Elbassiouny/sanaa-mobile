import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/localization/locale_provider.dart';
import '../../../core/theme/theme_provider.dart';
import '../../../core/utils/formatters.dart';
import '../../../domain/entities/customer.dart';
import '../../../domain/entities/product.dart';
import '../../../domain/entities/user_role.dart';
import '../../navigation/furniflow_navigation_shell.dart';
import '../../providers/ai_assistant_provider.dart';
import '../../providers/ai_chat_provider.dart';
import '../../providers/factory_dashboard_provider.dart';
import '../../providers/user_role_provider.dart';
import '../../widgets/furniflow_app_bar.dart';
import '../../widgets/furniflow_drawer.dart';
import '../ai_assistant/ai_chat_assistant_screen.dart';
import '../ai_assistant/ai_insights_screen.dart';
import '../costing/cost_analysis_screen.dart';
import '../quality/quality_checks_screen.dart';
import '../settings/settings_screen.dart';

/// Professional More screen hub organizing secondary modules into 4 distinct categories.
class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeProvider>().isDarkMode;
    final isArabic = context.watch<LocaleProvider>().isArabic;
    final roleProvider = Provider.of<UserRoleProvider?>(context);
    final currentRole = roleProvider?.currentRole ?? UserRole.factoryManager;
    final dashboard = Provider.of<FactoryDashboardProvider?>(context);
    final aiAssistant = Provider.of<AiAssistantProvider?>(context);
    final alertCount = (dashboard?.delayedOrdersCount ?? 0) +
        (dashboard?.lowStockMaterialsCount ?? 0);
    final insightsCount = aiAssistant?.insights.length ?? 0;

    return Scaffold(
      backgroundColor: isDark
          ? AppColors.darkBackground
          : AppColors.lightBackground,
      drawer: const FurniFlowDrawer(),
      appBar: FurniFlowAppBar(
        title: isArabic ? 'كافة الخدمات والوحدات' : 'Modules & Services',
        showBackButton: false,
      ),
      body: ListView(
        padding: const EdgeInsets.only(
          left: 16,
          right: 16,
          top: 12,
          bottom: 100,
        ),
        children: [
          // 1. Active Role & Plant Header Card
          _buildRoleHeaderCard(
            context,
            currentRole: currentRole,
            isDark: isDark,
            isArabic: isArabic,
            onRoleChanged: (newRole) {
              roleProvider?.setRole(newRole);
              final chatProvider = Provider.of<AiChatProvider?>(
                context,
                listen: false,
              );
              chatProvider?.setRole(newRole);
            },
          ),
          const SizedBox(height: 18),

          // 2. Factory Operations Section
          _buildSectionGroup(
            context,
            title: isArabic ? 'عمليات وتشغيل المصنع' : 'Factory Operations',
            icon: Icons.precision_manufacturing_rounded,
            isDark: isDark,
            isArabic: isArabic,
            children: [
              if (currentRole.canViewManufacturing)
                _buildModuleTile(
                  context,
                  title: isArabic
                      ? 'أوامر ومسارات التشغيل'
                      : 'Manufacturing Orders & Routing',
                  subtitle: isArabic
                      ? 'متابعة مراحل النجارة، الـ CNC، الصنفرة، الدهان، والتجميع'
                      : 'Track 6 shop-floor work centers and routing cards',
                  icon: Icons.alt_route_rounded,
                  isDark: isDark,
                  isArabic: isArabic,
                  onTap: () {
                    FurniFlowNavigationShell.switchToTab(context, 2);
                  },
                ),
              if (currentRole.canViewQualityControl)
                _buildModuleTile(
                  context,
                  title: isArabic
                      ? 'مراقبة الجودة وفحص العيوب'
                      : 'Quality Control (QC)',
                  subtitle: isArabic
                      ? 'تسجيل الفحص، عيوب القشرة والدهان، واعتماد المطابقة'
                      : 'Log pass/rework results, inspector sign-off & defect codes',
                  icon: Icons.verified_rounded,
                  isDark: isDark,
                  isArabic: isArabic,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const QualityChecksScreen(),
                      ),
                    );
                  },
                ),
              _buildModuleTile(
                context,
                title: isArabic
                    ? 'ماسح الباركود وQR للشحن'
                    : 'QR & Barcode Scanner',
                subtitle: isArabic
                    ? 'مسح كروت الأوامر، ملصقات التغليف، وتتبع خامات الأخشاب'
                    : 'Scan MO tags, timber batch labels & dispatch packages',
                icon: Icons.qr_code_scanner_rounded,
                isDark: isDark,
                isArabic: isArabic,
                onTap: () =>
                    _showBarcodeScannerModal(context, isDark, isArabic),
              ),
              _buildModuleTile(
                context,
                title: isArabic
                    ? 'مُهيئ ومصمم موديلات الأثاث'
                    : 'Furniture Configurator',
                subtitle: isArabic
                    ? 'كتالوج المقاسات، أنواع الأخشاب (زان/أرو)، ومقايسة الـ BOM'
                    : 'Dimensions, timber options & bill of materials specs',
                icon: Icons.view_in_ar_rounded,
                isDark: isDark,
                isArabic: isArabic,
                onTap: () =>
                    _showFurnitureConfiguratorModal(context, isDark, isArabic),
              ),
            ],
          ),

          // 3. Business Management Section
          _buildSectionGroup(
            context,
            title: isArabic
                ? 'الإدارة المالية والتجارية'
                : 'Business Management',
            icon: Icons.business_center_rounded,
            isDark: isDark,
            isArabic: isArabic,
            children: [
              if (currentRole.canViewCustomersCrm)
                _buildModuleTile(
                  context,
                  title: isArabic
                      ? 'العملاء والمعارض (CRM)'
                      : 'Customers & Showrooms (CRM)',
                  subtitle: isArabic
                      ? 'دليل معارض دمياط، شركات الفنادق، وسجل التعاقدات'
                      : 'Client registry, wholesale accounts & contracted projects',
                  icon: Icons.people_alt_rounded,
                  isDark: isDark,
                  isArabic: isArabic,
                  onTap: () =>
                      _showCustomersDirectoryModal(context, isDark, isArabic),
                ),
              if (currentRole.canViewPurchasing)
                _buildModuleTile(
                  context,
                  title: isArabic
                      ? 'المشتريات وتوريد الأخشاب'
                      : 'Purchasing & Raw Materials Requisitions',
                  subtitle: isArabic
                      ? 'طلبيات الزان والأرو والألواح مع الموردين وميناء دمياط'
                      : 'Timber import orders, veneer batches & lacquer supplies',
                  icon: Icons.shopping_cart_checkout_rounded,
                  isDark: isDark,
                  isArabic: isArabic,
                  onTap: () => _showPurchasingModal(context, isDark, isArabic),
                ),
              if (currentRole.canViewFinancials)
                _buildModuleTile(
                  context,
                  title: isArabic
                      ? 'محاكي التكلفة وانحراف الـ BOM'
                      : 'Cost Simulator & BOM Variance',
                  subtitle: isArabic
                      ? 'تحليل التكلفة المعيارية مقابل الفعلية وهوامش الأرباح'
                      : 'Actual vs standard BOM costs, labor hours & margins',
                  icon: Icons.query_stats_rounded,
                  isDark: isDark,
                  isArabic: isArabic,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const CostAnalysisScreen(),
                      ),
                    );
                  },
                ),
              if (currentRole.canViewTasksApprovals)
                _buildModuleTile(
                  context,
                  title: isArabic
                      ? 'المهام واعتمادات التشغيل'
                      : 'Tasks & Work Center Approvals',
                  subtitle: isArabic
                      ? 'اعتماد انتقال القطع بين الورش وأذونات الصرف'
                      : 'Routing handover sign-offs & workshop task allocation',
                  icon: Icons.task_alt_rounded,
                  isDark: isDark,
                  isArabic: isArabic,
                  onTap: () =>
                      _showTasksApprovalsModal(context, isDark, isArabic),
                ),
            ],
          ),

          // 4. Intelligence & Reports Section
          _buildSectionGroup(
            context,
            title: isArabic
                ? 'الذكاء والتحليلات المتقدمة'
                : 'Intelligence & Reports',
            icon: Icons.auto_awesome_rounded,
            isDark: isDark,
            isArabic: isArabic,
            children: [
              _buildModuleTile(
                context,
                title: isArabic
                    ? 'مساعد الأعمال الذكي (Chat Assistant)'
                    : 'AI Business Assistant (Chat)',
                subtitle: isArabic
                    ? 'طرح استفسارات فورية عن الأوامر المتأخرة، الخامات، والأرباح'
                    : 'Conversational queries for active orders, inventory & profits',
                icon: Icons.chat_bubble_outline_rounded,
                badgeText: 'AI',
                isDark: isDark,
                isArabic: isArabic,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const AiChatAssistantScreen(),
                    ),
                  );
                },
              ),
              _buildModuleTile(
                context,
                title: isArabic
                    ? 'توصيات الذكاء الصناعي (Factory Pulse)'
                    : 'Factory Pulse AI Insights',
                subtitle: isArabic
                    ? 'خوارزمية Nesting لقص الخشب، وتنبيهات اختناق كبائن الدهان'
                    : 'Wood nesting optimization & spray booth bottleneck alerts',
                icon: Icons.insights_rounded,
                badgeText: insightsCount > 0 ? insightsCount.toString() : null,
                isDark: isDark,
                isArabic: isArabic,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const AiInsightsScreen()),
                  );
                },
              ),
              _buildModuleTile(
                context,
                title: isArabic
                    ? 'التقارير التحليلية التنفيذية'
                    : 'Executive Factory Reports',
                subtitle: isArabic
                    ? 'معدل الإنجاز، نسبة الهدر، ومؤشرات كفاءة المعدات OEE'
                    : 'Production velocity, timber scrap yield & on-time delivery',
                icon: Icons.analytics_rounded,
                isDark: isDark,
                isArabic: isArabic,
                onTap: () =>
                    _showExecutiveReportsModal(context, isDark, isArabic),
              ),
              _buildModuleTile(
                context,
                title: isArabic
                    ? 'مركز الإشعارات والتنبيهات'
                    : 'Notifications & Floor Alerts',
                subtitle: isArabic
                    ? 'تنبيهات انخفاض رصيد الخامات وإخطارات فحص الجودة'
                    : 'Low stock threshold triggers & QC inspection updates',
                icon: Icons.notifications_active_rounded,
                badgeText: alertCount > 0 ? alertCount.toString() : null,
                isDark: isDark,
                isArabic: isArabic,
                onTap: () => _showNotificationsModal(context, isDark, isArabic),
              ),
            ],
          ),

          // 5. Administration Section
          _buildSectionGroup(
            context,
            title: isArabic
                ? 'إدارة النظام والإعدادات'
                : 'Administration & Settings',
            icon: Icons.tune_rounded,
            isDark: isDark,
            isArabic: isArabic,
            children: [
              _buildModuleTile(
                context,
                title: isArabic
                    ? 'المستخدمون ومستويات الصلاحيات'
                    : 'Users & Demo Role Switcher',
                subtitle: isArabic
                    ? 'التحويل بين المدير، مشرف الإنتاج، أمين المخزن، والمحاسب'
                    : 'Switch demo roles and audit module permission scopes',
                icon: Icons.manage_accounts_rounded,
                isDark: isDark,
                isArabic: isArabic,
                onTap: () => _showRoleSwitcherDialog(
                  context,
                  isDark,
                  isArabic,
                  roleProvider,
                ),
              ),
              _buildModuleTile(
                context,
                title: isArabic
                    ? 'المظهر واللغة (Appearance & Language)'
                    : 'Appearance & Language',
                subtitle: isArabic
                    ? 'التحويل بين العربية والإنجليزية والوضع الليلي'
                    : 'Toggle Light/Dark theme and Arabic/English language',
                icon: Icons.palette_outlined,
                isDark: isDark,
                isArabic: isArabic,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const SettingsScreen()),
                  );
                },
              ),
              _buildModuleTile(
                context,
                title: isArabic
                    ? 'بيانات المصنع والورش الصناعية'
                    : 'Damietta & Mansoura Plant Info',
                subtitle: isArabic
                    ? 'هنجر 1 (دمياط - شطا)، هنجر 2 (المنصورة - سندوب)'
                    : 'Facility locations, MES clusters & dispatch docks',
                icon: Icons.factory_outlined,
                isDark: isDark,
                isArabic: isArabic,
                onTap: () => _showPlantInfoModal(context, isDark, isArabic),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Header Profile Card
  // ---------------------------------------------------------------------------
  Widget _buildRoleHeaderCard(
    BuildContext context, {
    required UserRole currentRole,
    required bool isDark,
    required bool isArabic,
    required ValueChanged<UserRole> onRoleChanged,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(isDark ? 30 : 10),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isDark ? AppColors.woodPillDark : AppColors.woodPillLight,
              borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
            ),
            child: Icon(
              Icons.shield_rounded,
              size: 26,
              color: isDark ? AppColors.woodLight : AppColors.woodPrimary,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isArabic ? 'الدور التجريبي الحالي:' : 'Current Demo Role:',
                  style: TextStyle(
                    fontSize: 11,
                    color: isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.lightTextSecondary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  currentRole.localized(isArabic),
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: isDark
                        ? AppColors.darkTextPrimary
                        : AppColors.lightTextPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  isArabic
                      ? 'دمياط والمنصورة (نظام التصنيع والـ ERP)'
                      : 'Damietta & Mansoura MES/ERP',
                  style: TextStyle(
                    fontSize: 11,
                    color: isDark
                        ? AppColors.darkTextMuted
                        : AppColors.lightTextMuted,
                  ),
                ),
              ],
            ),
          ),
          PopupMenuButton<UserRole>(
            tooltip: isArabic ? 'تغيير الدور' : 'Switch Role',
            onSelected: onRoleChanged,
            itemBuilder: (ctx) => UserRole.values.map((r) {
              return PopupMenuItem(
                value: r,
                child: Text(r.localized(isArabic)),
              );
            }).toList(),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.woodPillDark
                    : AppColors.woodPillLight,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isDark ? AppColors.woodLight : AppColors.woodPrimary,
                ),
              ),
              child: Row(
                children: [
                  Text(
                    isArabic ? 'تبديل' : 'Switch',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: isDark
                          ? AppColors.woodLight
                          : AppColors.woodPrimary,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    Icons.arrow_drop_down,
                    size: 18,
                    color: isDark ? AppColors.woodLight : AppColors.woodPrimary,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Section Wrapper
  // ---------------------------------------------------------------------------
  Widget _buildSectionGroup(
    BuildContext context, {
    required String title,
    required IconData icon,
    required bool isDark,
    required bool isArabic,
    required List<Widget> children,
  }) {
    if (children.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
          child: Row(
            children: [
              Icon(
                icon,
                size: 18,
                color: isDark ? AppColors.woodLight : AppColors.woodPrimary,
              ),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  letterSpacing: isArabic ? 0.0 : 0.4,
                  color: isDark
                      ? AppColors.darkTextPrimary
                      : AppColors.lightTextPrimary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Container(
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkSurface : Colors.white,
            borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
            border: Border.all(
              color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
            ),
          ),
          child: Column(
            children: [
              for (int i = 0; i < children.length; i++) ...[
                children[i],
                if (i < children.length - 1)
                  Divider(
                    height: 1,
                    thickness: 0.8,
                    color: isDark
                        ? AppColors.darkBorder
                        : AppColors.lightBorder,
                  ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 18),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Module Tile
  // ---------------------------------------------------------------------------
  Widget _buildModuleTile(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    String? badgeText,
    required bool isDark,
    required bool isArabic,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.woodPillDark
                      : AppColors.woodPillLight,
                  borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                ),
                child: Icon(
                  icon,
                  size: 20,
                  color: isDark ? AppColors.woodLight : AppColors.woodPrimary,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          title,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: isDark
                                ? AppColors.darkTextPrimary
                                : AppColors.lightTextPrimary,
                          ),
                        ),
                        if (badgeText != null) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.woodPrimary,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              badgeText,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 11,
                        color: isDark
                            ? AppColors.darkTextSecondary
                            : AppColors.lightTextSecondary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              Icon(
                isArabic
                    ? Icons.chevron_left_rounded
                    : Icons.chevron_right_rounded,
                size: 20,
                color: isDark
                    ? AppColors.darkTextSecondary
                    : AppColors.lightTextSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Interactive Feature Modals & Sheets
  // ---------------------------------------------------------------------------
  void _showBarcodeScannerModal(
    BuildContext context,
    bool isDark,
    bool isArabic,
  ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? AppColors.darkSurface : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(
                  Icons.qr_code_scanner_rounded,
                  color: isDark ? AppColors.woodLight : AppColors.woodPrimary,
                  size: 28,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isArabic
                            ? 'ماسح الباركود وQR الصناعي'
                            : 'Industrial QR / Barcode Scanner',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: isDark
                              ? AppColors.darkTextPrimary
                              : AppColors.lightTextPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppColors.woodPillDark
                              : AppColors.woodPillLight,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          isArabic
                              ? 'قيد التطوير للمرحلة 4'
                              : 'Phase 4 In Development',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: isDark
                                ? AppColors.woodLight
                                : AppColors.woodPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.darkBackground
                    : AppColors.lightBackground,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                ),
              ),
              child: Text(
                isArabic
                    ? 'خاصية مسح كروت أوامر التشغيل (MO Cards) وملصقات الطرود عبر كاميرا الهاتف قيد التطوير للمرحلة الرابعة، وسيتم ربطها بماسح الباركود الميداني لتسجيل انتقال المراحل في الورش بدون إدخال يدوي.'
                    : 'Camera-based MO card and package label scanning is scheduled for Phase 4 to automate shop-floor stage tracking without manual data entry.',
                style: TextStyle(
                  fontSize: 13,
                  height: 1.5,
                  color: isDark
                      ? AppColors.darkTextSecondary
                      : AppColors.lightTextSecondary,
                ),
              ),
            ),
            const SizedBox(height: 20),
            OutlinedButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(isArabic ? 'إغلاق' : 'Close'),
            ),
          ],
        ),
      ),
    );
  }

  void _showFurnitureConfiguratorModal(
    BuildContext context,
    bool isDark,
    bool isArabic,
  ) {
    final dashboard = context.read<FactoryDashboardProvider?>();
    final repository = dashboard?.repository;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? AppColors.darkSurface : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        maxChildSize: 0.9,
        minChildSize: 0.4,
        expand: false,
        builder: (_, scroll) => FutureBuilder<List<Product>>(
          future: repository?.getProducts() ?? Future.value([]),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(color: AppColors.woodPrimary),
              );
            }
            final products = snapshot.data ?? [];
            return ListView(
              controller: scroll,
              padding: const EdgeInsets.all(20),
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      isArabic
                          ? 'كتالوج المنتجات والمواصفات (BOM)'
                          : 'Product Catalog & BOM Specs',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: isDark
                            ? AppColors.darkTextPrimary
                            : AppColors.lightTextPrimary,
                      ),
                    ),
                    Text(
                      '${products.length} ${isArabic ? "موديلات" : "models"}',
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark
                            ? AppColors.woodLight
                            : AppColors.woodPrimary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppColors.woodPillDark
                        : AppColors.woodPillLight,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    isArabic
                        ? 'مواصفات قياسية من قاعدة البيانات المحلية — أداة التهيئة البارامترية المخصصة (3D Configurator) مجدولة للمرحلة 3'
                        : 'Standard catalog specifications from local SQLite database — Custom parametric 3D configurator is scheduled for Phase 3',
                    style: TextStyle(
                      fontSize: 11,
                      color: isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.lightTextSecondary,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                for (final prod in products) ...[
                  _buildCatalogCard(
                    title: isArabic ? prod.nameAr : prod.nameEn,
                    sku: prod.sku,
                    price: Formatters.currency(
                      prod.basePrice,
                      isArabic: isArabic,
                    ),
                    timber: '${prod.woodType} • ${prod.dimensions}',
                    isDark: isDark,
                  ),
                  const SizedBox(height: 10),
                ],
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildCatalogCard({
    required String title,
    required String sku,
    required String price,
    required String timber,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkBackground : AppColors.lightBackground,
        borderRadius: BorderRadius.circular(12),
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
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: isDark
                        ? AppColors.darkTextPrimary
                        : AppColors.lightTextPrimary,
                  ),
                ),
              ),
              Text(
                price,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                  color: AppColors.statusPending,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'SKU: $sku • $timber',
            style: TextStyle(
              fontSize: 11,
              color: isDark
                  ? AppColors.darkTextSecondary
                  : AppColors.lightTextSecondary,
            ),
          ),
        ],
      ),
    );
  }

  void _showCustomersDirectoryModal(
    BuildContext context,
    bool isDark,
    bool isArabic,
  ) {
    final dashboard = context.read<FactoryDashboardProvider?>();
    final repository = dashboard?.repository;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? AppColors.darkSurface : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        maxChildSize: 0.9,
        minChildSize: 0.4,
        expand: false,
        builder: (_, scroll) => FutureBuilder<List<Customer>>(
          future: repository?.getCustomers() ?? Future.value([]),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(color: AppColors.woodPrimary),
              );
            }
            final customers = snapshot.data ?? [];
            return ListView(
              controller: scroll,
              padding: const EdgeInsets.all(20),
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      isArabic
                          ? 'سجل العملاء والمعارض المتعاقدة'
                          : 'Commercial Showrooms & Clients',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: isDark
                            ? AppColors.darkTextPrimary
                            : AppColors.lightTextPrimary,
                      ),
                    ),
                    Text(
                      '${customers.length} ${isArabic ? "عملاء" : "clients"}',
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark
                            ? AppColors.woodLight
                            : AppColors.woodPrimary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  isArabic
                      ? 'بيانات العملاء الفعلية المسجلة بقاعدة بيانات المصنع'
                      : 'Live registered clients from local SQLite database',
                  style: TextStyle(
                    fontSize: 11,
                    color: isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.lightTextSecondary,
                  ),
                ),
                const SizedBox(height: 14),
                for (final cust in customers) ...[
                  Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.darkBackground
                          : AppColors.lightBackground,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isDark
                            ? AppColors.darkBorder
                            : AppColors.lightBorder,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                cust.name,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                  color: isDark
                                      ? AppColors.darkTextPrimary
                                      : AppColors.lightTextPrimary,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? AppColors.woodPillDark
                                    : AppColors.woodPillLight,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                cust.customerType,
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: isDark
                                      ? AppColors.woodLight
                                      : AppColors.woodPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Icon(
                              Icons.location_on_outlined,
                              size: 14,
                              color: isDark
                                  ? AppColors.woodLight
                                  : AppColors.woodPrimary,
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                '${cust.city}${cust.address.isNotEmpty ? " • ${cust.address}" : ""}',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: isDark
                                      ? AppColors.darkTextSecondary
                                      : AppColors.lightTextSecondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(
                              Icons.phone_outlined,
                              size: 14,
                              color: isDark
                                  ? AppColors.woodLight
                                  : AppColors.woodPrimary,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              cust.phone,
                              style: TextStyle(
                                fontSize: 11,
                                color: isDark
                                    ? AppColors.darkTextSecondary
                                    : AppColors.lightTextSecondary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }

  void _showPurchasingModal(BuildContext context, bool isDark, bool isArabic) {
    _showHonestModuleStatusModal(
      context,
      title: isArabic
          ? 'المشتريات وتوريد الأخشاب'
          : 'Purchasing & Raw Materials Procurement',
      icon: Icons.shopping_cart_checkout_rounded,
      phaseText: isArabic ? 'مجدول للمرحلة الرابعة' : 'Scheduled for Phase 4',
      description: isArabic
          ? 'وحدة إدارة أوامر الشراء (Purchase Orders)، وطلبيات توريد الأخشاب من ميناء دمياط، ومستلزمات الإنتاج مع الموردين قيد التطوير للمرحلة الرابعة.\n\nلمتابعة أرصدة الخامات المتوفرة حالياً وتسجيل أذون الصرف والتسويات، يرجى الانتقال إلى تبويب المخزون.'
          : 'Supplier purchase orders, timber import requisitions, and vendor contract workflows are scheduled for Phase 4.\n\nTo view current material stock levels and record inventory moves, please navigate to the Inventory tab.',
      actionLabel: isArabic ? 'الانتقال إلى المخزون' : 'Go to Inventory',
      onAction: () {
        Navigator.of(context).pop();
        FurniFlowNavigationShell.switchToTab(context, 3);
      },
      isDark: isDark,
      isArabic: isArabic,
    );
  }

  void _showTasksApprovalsModal(
    BuildContext context,
    bool isDark,
    bool isArabic,
  ) {
    _showHonestModuleStatusModal(
      context,
      title: isArabic
          ? 'المهام واعتمادات التشغيل'
          : 'Tasks & Work Center Approvals',
      icon: Icons.task_alt_rounded,
      phaseText: isArabic ? 'مجدول للمرحلة الرابعة' : 'Scheduled for Phase 4',
      description: isArabic
          ? 'نظام توقيعات وتسليمات مراحل الإنتاج الرقمية (Routing sign-offs)، وتوزيع المهام اليومية على أسطوات الورش قيد التطوير للمرحلة الرابعة.\n\nيمكنك متابعة تقدم مراحل التشغيل الحالية لكل أمر إنتاج عبر تبويب الإنتاج.'
          : 'Digital work-center routing sign-offs and artisan task assignment workflows are scheduled for Phase 4.\n\nActive routing stages can currently be tracked under the Production tab.',
      actionLabel: isArabic ? 'الانتقال إلى أوامر التشغيل' : 'Go to Production',
      onAction: () {
        Navigator.of(context).pop();
        FurniFlowNavigationShell.switchToTab(context, 2);
      },
      isDark: isDark,
      isArabic: isArabic,
    );
  }

  void _showExecutiveReportsModal(
    BuildContext context,
    bool isDark,
    bool isArabic,
  ) {
    _showHonestModuleStatusModal(
      context,
      title: isArabic
          ? 'التقارير التحليلية والتنفيذية'
          : 'Executive Factory Reports',
      icon: Icons.analytics_rounded,
      phaseText: isArabic ? 'مجدول للمرحلة الخامسة' : 'Scheduled for Phase 5',
      description: isArabic
          ? 'تصدير التقارير التحليلية الرسمية بصيغ PDF وExcel وحساب مؤشرات كفاءة المعدات (OEE) ومعدلات الفاقد مجدول للمرحلة الخامسة.\n\nجميع مؤشرات المصنع الحالية تُحسب لحظياً وبدقة من قاعدة البيانات عبر لوحة تحكم المصنع.'
          : 'Official analytical PDF and Excel exports, along with OEE and timber scrap yields, are scheduled for Phase 5.\n\nReal-time factory KPIs are calculated live from the local database on the Factory Dashboard.',
      actionLabel: isArabic ? 'الانتقال إلى لوحة التحكم' : 'Go to Dashboard',
      onAction: () {
        Navigator.of(context).pop();
        FurniFlowNavigationShell.switchToTab(context, 0);
      },
      isDark: isDark,
      isArabic: isArabic,
    );
  }

  void _showNotificationsModal(
    BuildContext context,
    bool isDark,
    bool isArabic,
  ) {
    final dashboard = context.read<FactoryDashboardProvider?>();
    final delayedCount = dashboard?.delayedOrdersCount ?? 0;
    final lowStockCount = dashboard?.lowStockMaterialsCount ?? 0;
    final totalAlerts = delayedCount + lowStockCount;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? AppColors.darkSurface : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(
                  Icons.notifications_active_rounded,
                  color: totalAlerts > 0
                      ? AppColors.statusPending
                      : (isDark ? AppColors.woodLight : AppColors.woodPrimary),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    isArabic
                        ? 'مركز الإشعارات والتنبيهات الميدانية'
                        : 'Shop Floor Alert Feed',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: isDark
                          ? AppColors.darkTextPrimary
                          : AppColors.lightTextPrimary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (totalAlerts == 0) ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.darkBackground
                      : AppColors.lightBackground,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.check_circle_rounded,
                      color: AppColors.statusCompleted,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        isArabic
                            ? 'جميع مؤشرات المصنع طبيعية — لا توجد طلبات متأخرة أو خامات منخفضة الرصيد حالياً.'
                            : 'All shop floor metrics normal — no delayed orders or low inventory alerts.',
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark
                              ? AppColors.darkTextSecondary
                              : AppColors.lightTextSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ] else ...[
              if (lowStockCount > 0)
                Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.statusRework.withAlpha(isDark ? 40 : 25),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.statusRework.withAlpha(100),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.inventory_2_rounded,
                        color: AppColors.statusRework,
                        size: 22,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isArabic
                                  ? 'تنبيه مخزون: $lowStockCount خامات قاربت على النفاد'
                                  : 'Inventory: $lowStockCount materials below safety threshold',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              isArabic
                                  ? 'توجد خامات بلغت حد إعادة الطلب الأدنى أو أقل.'
                                  : 'Stock levels reached minimum threshold. Action needed.',
                              style: TextStyle(
                                fontSize: 11,
                                color: isDark
                                    ? AppColors.darkTextSecondary
                                    : AppColors.lightTextSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.of(ctx).pop();
                          FurniFlowNavigationShell.switchToTab(context, 3);
                        },
                        child: Text(isArabic ? 'المخزن' : 'View'),
                      ),
                    ],
                  ),
                ),
              if (delayedCount > 0)
                Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.statusPending.withAlpha(isDark ? 40 : 25),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.statusPending.withAlpha(100),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.schedule_rounded,
                        color: AppColors.statusPending,
                        size: 22,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isArabic
                                  ? 'تنبيه تأخير: $delayedCount طلب تجاوز موعد التسليم'
                                  : 'Delay: $delayedCount order past promised delivery date',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              isArabic
                                  ? 'يرجى مراجعة قائمة الطلبات المتأخرة لتحديث جدول الشحن.'
                                  : 'Please review delayed orders list to update dispatch schedule.',
                              style: TextStyle(
                                fontSize: 11,
                                color: isDark
                                    ? AppColors.darkTextSecondary
                                    : AppColors.lightTextSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.of(ctx).pop();
                          FurniFlowNavigationShell.switchToTab(context, 1);
                        },
                        child: Text(isArabic ? 'الطلبات' : 'View'),
                      ),
                    ],
                  ),
                ),
            ],
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(isArabic ? 'إغلاق' : 'Close'),
            ),
          ],
        ),
      ),
    );
  }

  void _showHonestModuleStatusModal(
    BuildContext context, {
    required String title,
    required IconData icon,
    required String phaseText,
    required String description,
    required String actionLabel,
    required VoidCallback onAction,
    required bool isDark,
    required bool isArabic,
  }) {
    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? AppColors.darkSurface : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(
                  icon,
                  color: isDark ? AppColors.woodLight : AppColors.woodPrimary,
                  size: 28,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: isDark
                              ? AppColors.darkTextPrimary
                              : AppColors.lightTextPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppColors.woodPillDark
                              : AppColors.woodPillLight,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          phaseText,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: isDark
                                ? AppColors.woodLight
                                : AppColors.woodPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.darkBackground
                    : AppColors.lightBackground,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                ),
              ),
              child: Text(
                description,
                style: TextStyle(
                  fontSize: 13,
                  height: 1.5,
                  color: isDark
                      ? AppColors.darkTextSecondary
                      : AppColors.lightTextSecondary,
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(ctx).pop(),
                    child: Text(isArabic ? 'إغلاق' : 'Close'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: onAction,
                    child: Text(actionLabel),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showPlantInfoModal(BuildContext context, bool isDark, bool isArabic) {
    _showSimpleInfoModal(
      context,
      title: isArabic
          ? 'بيانات منشآت المصنع'
          : 'Damietta & Mansoura MES Cluster',
      body: isArabic
          ? '• هنجر 1 (دمياط - شطا): ورش النجارة الآلية، التفريغ بالـ CNC، وكبائن الدهان الكبرى.\n'
                '• هنجر 2 (المنصورة - سندوب): ورش التنجيد الفاخر، صالونات التصدير، ومخازن الأقمشة.\n'
                '• مركز اللوجستيات: رصيف الشحن بميناء دمياط ومستودع التوزيع المركزي.'
          : '• Plant 1 (Damietta - Shata): Heavy joinery, 5-axis CNC router & Italian spray booths.\n'
                '• Plant 2 (Mansoura - Sandub): Luxury upholstery, tufting lines & fabric warehouse.\n'
                '• Logistics Hub: Export dispatch dock & container staging yard.',
      isDark: isDark,
      isArabic: isArabic,
    );
  }

  void _showRoleSwitcherDialog(
    BuildContext context,
    bool isDark,
    bool isArabic,
    UserRoleProvider? roleProvider,
  ) {
    if (roleProvider == null) return;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: isDark ? AppColors.darkSurface : Colors.white,
        title: Text(
          isArabic ? 'تبديل الدور التجريبي' : 'Switch Demo User Role',
          style: TextStyle(
            color: isDark
                ? AppColors.darkTextPrimary
                : AppColors.lightTextPrimary,
            fontSize: 16,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: UserRole.values.map((role) {
            final isSelected = role == roleProvider.currentRole;
            return ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 8),
              leading: Icon(
                isSelected
                    ? Icons.radio_button_checked_rounded
                    : Icons.radio_button_off_rounded,
                color: isSelected
                    ? (isDark ? AppColors.woodLight : AppColors.woodPrimary)
                    : (isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.lightTextSecondary),
              ),
              title: Text(
                role.localized(isArabic),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  color: isDark
                      ? AppColors.darkTextPrimary
                      : AppColors.lightTextPrimary,
                ),
              ),
              onTap: () {
                roleProvider.setRole(role);
                final chatProvider = Provider.of<AiChatProvider?>(
                  context,
                  listen: false,
                );
                chatProvider?.setRole(role);
                Navigator.of(ctx).pop();
              },
            );
          }).toList(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(isArabic ? 'إغلاق' : 'Close'),
          ),
        ],
      ),
    );
  }

  void _showSimpleInfoModal(
    BuildContext context, {
    required String title,
    required String body,
    required bool isDark,
    required bool isArabic,
  }) {
    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? AppColors.darkSurface : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: isDark
                    ? AppColors.darkTextPrimary
                    : AppColors.lightTextPrimary,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              body,
              style: TextStyle(
                fontSize: 13,
                height: 1.5,
                color: isDark
                    ? AppColors.darkTextSecondary
                    : AppColors.lightTextSecondary,
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(isArabic ? 'تم' : 'Done'),
            ),
          ],
        ),
      ),
    );
  }
}
