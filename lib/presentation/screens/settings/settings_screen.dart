import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/localization/locale_provider.dart';
import '../../../core/theme/theme_provider.dart';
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
