import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/localization/locale_provider.dart';
import '../../../core/theme/theme_provider.dart';
import '../../../core/utils/formatters.dart';
import '../../../domain/entities/quality_check.dart';
import '../../providers/quality_provider.dart';
import '../../widgets/furniflow_app_bar.dart';

class QualityChecksScreen extends StatefulWidget {
  const QualityChecksScreen({super.key});

  @override
  State<QualityChecksScreen> createState() => _QualityChecksScreenState();
}

class _QualityChecksScreenState extends State<QualityChecksScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<QualityProvider>().loadQualityChecks();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<QualityProvider>();
    final isDark = context.watch<ThemeProvider>().isDarkMode;
    final isArabic = context.watch<LocaleProvider>().isArabic;
    final loc = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: isDark
          ? AppColors.darkBackground
          : AppColors.lightBackground,
      appBar: FurniFlowAppBar(
        title: loc.text('quality_control'),
        showBackButton: true,
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: isDark
            ? AppColors.darkButtonBg
            : AppColors.lightButtonBg,
        foregroundColor: isDark
            ? AppColors.darkButtonFg
            : AppColors.lightButtonFg,
        onPressed: () => _showAddQcDialog(context, isArabic, loc),
        child: const Icon(Icons.add),
      ),
      body: provider.isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.woodPrimary),
            )
          : provider.checks.isEmpty
          ? Center(child: Text(loc.text('no_data')))
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: provider.checks.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final check = provider.checks[index];
                return _buildQcCard(
                  context,
                  check: check,
                  isDark: isDark,
                  isArabic: isArabic,
                );
              },
            ),
    );
  }

  Widget _buildQcCard(
    BuildContext context, {
    required QualityCheck check,
    required bool isDark,
    required bool isArabic,
  }) {
    Color resColor;
    switch (check.result) {
      case QcResult.passed:
        resColor = AppColors.statusCompleted;
        break;
      case QcResult.rework:
        resColor = AppColors.statusPending;
        break;
      case QcResult.rejected:
        resColor = AppColors.statusRework;
        break;
    }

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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                check.inspectorName,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: isDark
                      ? AppColors.darkTextPrimary
                      : AppColors.lightTextPrimary,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: resColor.withAlpha(20),
                  borderRadius: BorderRadius.circular(AppDimensions.radiusXs),
                ),
                child: Text(
                  check.result.localized(isArabic),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: resColor,
                  ),
                ),
              ),
            ],
          ),
          if (check.notes != null && check.notes!.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              check.notes!,
              style: TextStyle(
                fontSize: 13,
                color: isDark
                    ? AppColors.darkTextSecondary
                    : AppColors.lightTextSecondary,
              ),
            ),
          ],
          const SizedBox(height: 8),
          Text(
            Formatters.date(check.timestamp, isArabic: isArabic),
            style: TextStyle(
              fontSize: 11,
              color: isDark ? AppColors.woodLight : AppColors.woodPrimary,
            ),
          ),
        ],
      ),
    );
  }

  void _showAddQcDialog(
    BuildContext context,
    bool isArabic,
    AppLocalizations loc,
  ) {
    final inspectorController = TextEditingController(
      text: 'مهندس الجودة - ورش دمياط',
    );
    final notesController = TextEditingController();
    QcResult result = QcResult.passed;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDlgState) => AlertDialog(
          title: Text(
            isArabic ? 'تسجيل فحص جودة جديد' : 'New Quality Inspection',
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: inspectorController,
                decoration: InputDecoration(
                  labelText: isArabic ? 'اسم المفتش / الفني' : 'Inspector Name',
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<QcResult>(
                initialValue: result,
                decoration: InputDecoration(
                  labelText: isArabic ? 'نتيجة الفحص' : 'Result',
                ),
                items: QcResult.values.map((r) {
                  return DropdownMenuItem(
                    value: r,
                    child: Text(r.localized(isArabic)),
                  );
                }).toList(),
                onChanged: (val) {
                  if (val != null) setDlgState(() => result = val);
                },
              ),
              const SizedBox(height: 12),
              TextField(
                controller: notesController,
                decoration: InputDecoration(
                  labelText: isArabic
                      ? 'ملاحظات الفحص / كود العيب'
                      : 'Inspection Notes',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(loc.text('cancel')),
            ),
            ElevatedButton(
              onPressed: () async {
                await context.read<QualityProvider>().recordCheck(
                  moId: 'mo-001',
                  inspectorName: inspectorController.text.trim(),
                  result: result,
                  notes: notesController.text.trim(),
                );
                if (ctx.mounted) Navigator.of(ctx).pop();
              },
              child: Text(loc.text('confirm')),
            ),
          ],
        ),
      ),
    );
  }
}
