import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/localization/locale_provider.dart';
import '../../../core/theme/theme_provider.dart';
import '../../providers/factory_dashboard_provider.dart';
import '../../providers/inventory_provider.dart';
import '../../providers/manufacturing_provider.dart';
import '../../providers/sales_orders_provider.dart';
import '../../widgets/furniflow_app_bar.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final localeProvider = context.watch<LocaleProvider>();
    final isDark = themeProvider.isDarkMode;
    final isArabic = localeProvider.isArabic;
    final loc = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: isDark
          ? AppColors.darkBackground
          : AppColors.lightBackground,
      appBar: FurniFlowAppBar(
        title: loc.text('settings'),
        showBackButton: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          _buildCard(
            isDark: isDark,
            title: isArabic ? 'تفضيلات التطبيق' : 'App Preferences',
            children: [
              SwitchListTile(
                title: Text(loc.text('switch_theme')),
                subtitle: Text(
                  isDark ? 'Dark Theme (Espresso)' : 'Light Theme (Parchment)',
                ),
                value: isDark,
                activeThumbColor: AppColors.woodLight,
                onChanged: (_) => themeProvider.toggleTheme(),
              ),
              const Divider(),
              ListTile(
                title: Text(loc.text('language')),
                subtitle: Text(
                  isArabic ? loc.text('arabic') : loc.text('english'),
                ),
                trailing: TextButton(
                  onPressed: () => localeProvider.toggleLocale(),
                  child: Text(
                    isArabic ? 'Switch to English' : 'التحويل للعربية',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: isDark
                          ? AppColors.woodLight
                          : AppColors.woodPrimary,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildCard(
            isDark: isDark,
            title: isArabic
                ? 'بيئة التشغيل وقاعدة البيانات'
                : 'System & Architecture',
            children: [
              _infoTile(
                isDark: isDark,
                title: isArabic ? 'نظام التخزين المحلي' : 'Local Persistence',
                value: 'SQLite (Relational Engine / FFI Ready)',
              ),
              _infoTile(
                isDark: isDark,
                title: isArabic ? 'المجمع الصناعي' : 'Industrial Cluster',
                value: isArabic
                    ? 'دمياط (شطا) والمنصورة، مصر'
                    : 'Damietta & Mansoura, Egypt',
              ),
              _infoTile(
                isDark: isDark,
                title: isArabic
                    ? 'المعمارية البرمجية'
                    : 'Software Architecture',
                value: 'Clean Architecture (Core, Domain, Data, Presentation)',
              ),
              _infoTile(
                isDark: isDark,
                title: isArabic ? 'الإصدار' : 'App Version',
                value: '1.0.0 (Release Master)',
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildCard(
            isDark: isDark,
            title: isArabic ? 'بيانات العرض التجريبي' : 'Demo Factory Data',
            children: [
              Text(
                isArabic
                    ? 'إعادة ضبط قاعدة البيانات المحلية بالبيانات النموذجية الخاصة بمصانع دمياط وتحديث التواريخ لتكون متزامنة مع اليوم.'
                    : 'Reset the local SQLite database to realistic Damietta factory demo seed data with all dates synchronized to today.',
                style: TextStyle(
                  fontSize: 12,
                  color: isDark
                      ? AppColors.darkTextSecondary
                      : AppColors.lightTextSecondary,
                ),
              ),
              const SizedBox(height: 14),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.statusRework,
                  side: const BorderSide(color: AppColors.statusRework),
                  minimumSize: const Size.fromHeight(48),
                ),
                icon: const Icon(Icons.restore_rounded),
                label: Text(
                  isArabic
                      ? 'إعادة ضبط بيانات العرض (تجريبي)'
                      : 'Reset Demo Data (Demo Only)',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                onPressed: () => _showResetDemoConfirmation(context, isArabic),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showResetDemoConfirmation(BuildContext context, bool isArabic) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          isArabic ? 'إعادة ضبط بيانات العرض' : 'Reset Demo Data',
        ),
        content: Text(
          isArabic
              ? 'هل تريد بالتأكيد إعادة ضبط بيانات الورشة التجريبية؟ سيتم مسح أي تعديلات محلية وإعادة تهيئة الورشة بالبيانات النموذجية المعتمدة بتواريخ متزامنة مع اليوم.\n\n(مخصص للعرض التجريبي فقط)'
              : 'Are you sure you want to reset demo factory data? Any local changes will be cleared and re-initialized with realistic seed data synchronized to today.\n\n(Intended for demo purposes only)',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(isArabic ? 'إلغاء' : 'Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.statusRework,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              Navigator.of(ctx).pop();
              final dashboard =
                  Provider.of<FactoryDashboardProvider?>(context, listen: false);
              final salesProvider =
                  Provider.of<SalesOrdersProvider?>(context, listen: false);
              final moProvider =
                  Provider.of<ManufacturingProvider?>(context, listen: false);
              final invProvider =
                  Provider.of<InventoryProvider?>(context, listen: false);
              final messenger = ScaffoldMessenger.of(context);

              if (dashboard != null) {
                await dashboard.repository.resetDemoData();
                await dashboard.loadDashboardData();
                salesProvider?.loadOrders();
                moProvider?.loadManufacturingOrders();
                invProvider?.loadInventory();
                messenger.showSnackBar(
                  SnackBar(
                    content: Text(
                      isArabic
                          ? 'تمت إعادة ضبط بيانات الورشة بنجاح'
                          : 'Demo factory data reset successfully',
                    ),
                    backgroundColor: AppColors.statusCompleted,
                  ),
                );
              }
            },
            child: Text(isArabic ? 'تأكيد إعادة الضبط' : 'Confirm Reset'),
          ),
        ],
      ),
    );
  }

  Widget _buildCard({
    required bool isDark,
    required String title,
    required List<Widget> children,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: isDark ? AppColors.woodLight : AppColors.woodPrimary,
            ),
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }

  Widget _infoTile({
    required bool isDark,
    required String title,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 13,
              color: isDark
                  ? AppColors.darkTextSecondary
                  : AppColors.lightTextSecondary,
            ),
          ),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: isDark
                    ? AppColors.darkTextPrimary
                    : AppColors.lightTextPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
