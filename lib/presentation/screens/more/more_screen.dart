import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/localization/locale_provider.dart';
import '../../../core/theme/theme_provider.dart';
import '../../../domain/entities/user_role.dart';
import '../../navigation/furniflow_navigation_shell.dart';
import '../../providers/ai_chat_provider.dart';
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
                badgeText: '3',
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
                badgeText: '2',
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
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(
                  Icons.qr_code_scanner_rounded,
                  color: isDark ? AppColors.woodLight : AppColors.woodPrimary,
                ),
                const SizedBox(width: 10),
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
              ],
            ),
            const SizedBox(height: 16),
            Container(
              height: 160,
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.darkBackground
                    : AppColors.lightBackground,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isDark ? AppColors.woodLight : AppColors.woodPrimary,
                  width: 1.5,
                ),
              ),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.camera_alt_outlined,
                      size: 44,
                      color: isDark
                          ? AppColors.woodLight
                          : AppColors.woodPrimary,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      isArabic
                          ? 'وجه الكاميرا نحو كود أمر التشغيل أو الطرد'
                          : 'Align camera with MO card or package label',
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
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.of(ctx).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      isArabic
                          ? 'تم مسح طرد MO-2026-0889 (صالون كابوتينيه دمياط)'
                          : 'Scanned MO-2026-0889 (Damietta Salon Set)',
                    ),
                    backgroundColor: AppColors.statusCompleted,
                  ),
                );
              },
              icon: const Icon(Icons.flash_on_rounded),
              label: Text(
                isArabic ? 'محاكاة قراءة كود جاهز' : 'Simulate Tag Scan',
              ),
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
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? AppColors.darkSurface : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        maxChildSize: 0.85,
        minChildSize: 0.4,
        expand: false,
        builder: (_, scroll) => ListView(
          controller: scroll,
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              isArabic
                  ? 'مُهيئ الموديلات ومقايسات الأثاث'
                  : 'Furniture Configurator & BOM Specs',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: isDark
                    ? AppColors.darkTextPrimary
                    : AppColors.lightTextPrimary,
              ),
            ),
            const SizedBox(height: 12),
            _buildCatalogCard(
              title: isArabic
                  ? 'غرفة نوم ماستر (موديل فينيسيا)'
                  : 'Master Bedroom (Venice)',
              sku: 'FURN-BED-001',
              price: '85,000 EGP',
              timber: isArabic
                  ? 'خشب زان أحمر روماني + قشرة أرو'
                  : 'Romanian Beech + Oak Veneer',
              isDark: isDark,
            ),
            const SizedBox(height: 10),
            _buildCatalogCard(
              title: isArabic
                  ? 'سفرة كاملة 8 كراسي (موديل ميلانو)'
                  : 'Dining Set 8 Chairs (Milano)',
              sku: 'FURN-DIN-002',
              price: '64,000 EGP',
              timber: isArabic
                  ? 'خشب أرو طبيعي + دهان بولي يوريثان'
                  : 'White Oak + Polyurethane',
              isDark: isDark,
            ),
            const SizedBox(height: 10),
            _buildCatalogCard(
              title: isArabic
                  ? 'صالون كابوتينيه مذهب كلاسيك'
                  : 'Classic Tufted Salon (Damietta)',
              sku: 'FURN-SAL-003',
              price: '72,000 EGP',
              timber: isArabic
                  ? 'زان مجفف + ورق دهب إيطالي'
                  : 'Dried Beech + Italian Gold Leaf',
              isDark: isDark,
            ),
          ],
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
    _showSimpleInfoModal(
      context,
      title: isArabic
          ? 'سجل العملاء والمعارض المتعاقدة'
          : 'Commercial Showrooms & Clients',
      body: isArabic
          ? '1. مجموعة قصر الدشاش للتصدير (دمياط الجديدة) — نشط\n'
                '2. شركة الأندلس للتجهيزات الفندقية (المنصورة) — نشط\n'
                '3. معرض روتانا للأثاث الفاخر (شطا) — مؤكد\n'
                '4. تعاقدات فنادق الساحل الشمالي — قيد المقايسة'
          : '1. Qasr El-Dashash Export Group (New Damietta) — Active\n'
                '2. Al-Andalus Hotel Fit-outs (Mansoura) — Active\n'
                '3. Rotana Luxury Showroom (Shata) — Confirmed\n'
                '4. North Coast Resort Furnishings — Quoted',
      isDark: isDark,
      isArabic: isArabic,
    );
  }

  void _showPurchasingModal(BuildContext context, bool isDark, bool isArabic) {
    _showSimpleInfoModal(
      context,
      title: isArabic
          ? 'طلبيات شراء الأخشاب والتوريدات'
          : 'Timber Procurement & Orders',
      body: isArabic
          ? '• PO-2026-081: 20 م³ خشب زان روماني (وصول ميناء دمياط 14/10)\n'
                '• PO-2026-082: 8 م³ خشب أرو يوغوسلافي (اعتماد أمين المخزن)\n'
                '• PO-2026-083: 150 لوح MDF إسباني 18 مم (في مستودع شطا)'
          : '• PO-2026-081: 20 m³ Steamed Beech (Damietta Port ETA 14/10)\n'
                '• PO-2026-082: 8 m³ Yugoslavian Oak (Warehouse Approved)\n'
                '• PO-2026-083: 150 Spanish MDF Sheets 18mm (In Stock)',
      isDark: isDark,
      isArabic: isArabic,
    );
  }

  void _showTasksApprovalsModal(
    BuildContext context,
    bool isDark,
    bool isArabic,
  ) {
    _showSimpleInfoModal(
      context,
      title: isArabic
          ? 'اعتمادات مراحل خطوط الإنتاج'
          : 'Work Center Routing Sign-offs',
      body: isArabic
          ? '• نجارة: تم اعتماد شاسيه صالون كابوتينيه (أسطى أحمد رضوان)\n'
                '• دهان: في انتظار اعتماد عينة اللون الدوكو البيج (المشرف)\n'
                '• تجميع: 4 كروت جاهزة للترحيل للتغليف والشحن'
          : '• Carpentry: Frame signed off by Master Joiner\n'
                '• Finishing: Color chip pending supervisor sign-off\n'
                '• Assembly: 4 completed sets queued for packaging',
      isDark: isDark,
      isArabic: isArabic,
    );
  }

  void _showExecutiveReportsModal(
    BuildContext context,
    bool isDark,
    bool isArabic,
  ) {
    _showSimpleInfoModal(
      context,
      title: isArabic
          ? 'التقارير التنفيذية للمصنع'
          : 'Executive Manufacturing KPI',
      body: isArabic
          ? '• إجمالي الطلبات النشطة: 34 طلباً\n'
                '• نسبة الالتزام بموعد التسليم: 96.4%\n'
                '• متوسط فاقد الأخشاب بعد تحسين Nesting: 4.8%\n'
                '• إنتاجية كبائن الدهان: 28 قطعة / يوم'
          : '• Active Manufacturing Runs: 34 orders\n'
                '• On-time Delivery Adherence: 96.4%\n'
                '• Timber Scrap Rate with Nesting: 4.8%\n'
                '• Spray Booth Daily Output: 28 units / day',
      isDark: isDark,
      isArabic: isArabic,
    );
  }

  void _showNotificationsModal(
    BuildContext context,
    bool isDark,
    bool isArabic,
  ) {
    _showSimpleInfoModal(
      context,
      title: isArabic ? 'مركز الإشعارات والتنبيهات' : 'Shop Floor Alert Feed',
      body: isArabic
          ? '• [عاجل] خشب زان روماني وصل إلى حد إعادة الطلب الأدنى (المخزن)\n'
                '• [تنبيه] تكدس 8 كروت تشغيل في كابينة الدهان (ورش دمياط)\n'
                '• [جودة] تم فحص طقم سفرة ميلانو بنجاح بدون ملاحظات'
          : '• [Urgent] Beechwood stock reached reorder limit (Warehouse)\n'
                '• [Warning] 8 work orders queued at finishing booth (Damietta)\n'
                '• [QC] Dining set inspected with 0 defects',
      isDark: isDark,
      isArabic: isArabic,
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
