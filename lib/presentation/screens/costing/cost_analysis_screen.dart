import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/localization/locale_provider.dart';
import '../../../core/theme/theme_provider.dart';
import '../../../core/utils/formatters.dart';
import '../../../domain/entities/cost_ledger.dart';
import '../../../domain/entities/money.dart';
import '../../providers/costing_provider.dart';
import '../../providers/manufacturing_provider.dart';
import '../../widgets/furniflow_app_bar.dart';

class CostAnalysisScreen extends StatefulWidget {
  const CostAnalysisScreen({super.key});

  @override
  State<CostAnalysisScreen> createState() => _CostAnalysisScreenState();
}

class _CostAnalysisScreenState extends State<CostAnalysisScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final mProvider = context.read<ManufacturingProvider>();
      await mProvider.loadManufacturingOrders();
      if (!mounted) return;
      if (mProvider.manufacturingOrders.isNotEmpty) {
        context.read<CostingProvider>().loadCostingForMo(
          mProvider.manufacturingOrders.first,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final mProvider = context.watch<ManufacturingProvider>();
    final cProvider = context.watch<CostingProvider>();
    final isDark = context.watch<ThemeProvider>().isDarkMode;
    final isArabic = context.watch<LocaleProvider>().isArabic;
    final loc = AppLocalizations.of(context);

    final currentMo =
        cProvider.selectedMo ??
        (mProvider.manufacturingOrders.isNotEmpty
            ? mProvider.manufacturingOrders.first
            : null);

    final estimated = currentMo?.estimatedCost ?? Money.zero;
    final actual = cProvider.totalActualCost.inPiastres > 0
        ? cProvider.totalActualCost
        : (currentMo?.actualCost ?? Money.zero);
    final variance = actual - estimated;
    final variancePercent = estimated.inPiastres > 0
        ? (variance.inPiastres / estimated.inPiastres) * 100
        : 0.0;

    return Scaffold(
      backgroundColor: isDark
          ? AppColors.darkBackground
          : AppColors.lightBackground,
      appBar: FurniFlowAppBar(
        title: loc.text('cost_variance'),
        showBackButton: true,
      ),
      floatingActionButton: currentMo != null
          ? FloatingActionButton(
              backgroundColor: isDark
                  ? AppColors.darkButtonBg
                  : AppColors.lightButtonBg,
              foregroundColor: isDark
                  ? AppColors.darkButtonFg
                  : AppColors.lightButtonFg,
              onPressed: () =>
                  _showAddCostDialog(context, currentMo.id, isArabic, loc),
              child: const Icon(Icons.add),
            )
          : null,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // MO Selector
            if (mProvider.manufacturingOrders.isNotEmpty)
              DropdownButtonFormField<String>(
                initialValue: currentMo?.id,
                decoration: InputDecoration(
                  labelText: isArabic
                      ? 'اختر أمر التشغيل'
                      : 'Select Manufacturing Order',
                ),
                items: mProvider.manufacturingOrders.map((mo) {
                  return DropdownMenuItem(
                    value: mo.id,
                    child: Text(
                      "${mo.moNumber} (${mo.product?.localizedName(isArabic) ?? ''})",
                    ),
                  );
                }).toList(),
                onChanged: (id) {
                  if (id != null) {
                    final mo = mProvider.manufacturingOrders.firstWhere(
                      (m) => m.id == id,
                    );
                    cProvider.loadCostingForMo(mo);
                  }
                },
              ),
            const SizedBox(height: 16),

            // Variance Summary Card
            Container(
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
                    isArabic
                        ? 'مقارنة المقايسة بالتكلفة الفعلية (Estimated vs Actual)'
                        : 'BOM Cost Comparison',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: isDark
                          ? AppColors.woodLight
                          : AppColors.woodPrimary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _statCol(
                        label: loc.text('estimated_cost'),
                        value: Formatters.currency(
                          estimated,
                          isArabic: isArabic,
                        ),
                        isDark: isDark,
                      ),
                      _statCol(
                        label: loc.text('actual_cost'),
                        value: Formatters.currency(actual, isArabic: isArabic),
                        isDark: isDark,
                        color: variance > Money.zero
                            ? AppColors.statusPending
                            : AppColors.statusCompleted,
                      ),
                      _statCol(
                        label: isArabic ? 'الانحراف' : 'Variance',
                        value:
                            "${variancePercent > 0 ? '+' : ''}${variancePercent.toStringAsFixed(1)}%",
                        isDark: isDark,
                        color: variance > Money.zero
                            ? AppColors.statusRework
                            : AppColors.statusCompleted,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Cost Ledger Breakdown
            Text(
              isArabic
                  ? 'قيود التكلفة المسجلة (Cost Ledger Entries)'
                  : 'Cost Ledger Entries',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: isDark
                    ? AppColors.darkTextPrimary
                    : AppColors.lightTextPrimary,
              ),
            ),
            const SizedBox(height: 10),

            if (cProvider.isLoading)
              const Center(
                child: CircularProgressIndicator(color: AppColors.woodPrimary),
              )
            else if (cProvider.costEntries.isEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Text(loc.text('no_data')),
                ),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: cProvider.costEntries.length,
                separatorBuilder: (context, index) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final entry = cProvider.costEntries[index];
                  return Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.darkSurface
                          : AppColors.lightSurface,
                      borderRadius: BorderRadius.circular(
                        AppDimensions.radiusSm,
                      ),
                      border: Border.all(
                        color: isDark
                            ? AppColors.darkBorder
                            : AppColors.lightBorder,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                entry.category.localized(isArabic),
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: isDark
                                      ? AppColors.darkTextPrimary
                                      : AppColors.lightTextPrimary,
                                ),
                              ),
                              if (entry.description != null)
                                Text(
                                  entry.description!,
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
                        Text(
                          Formatters.currency(entry.amount, isArabic: isArabic),
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: isDark
                                ? AppColors.woodLight
                                : AppColors.woodPrimary,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _statCol({
    required String label,
    required String value,
    required bool isDark,
    Color? color,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: isDark
                ? AppColors.darkTextSecondary
                : AppColors.lightTextSecondary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color:
                color ??
                (isDark
                    ? AppColors.darkTextPrimary
                    : AppColors.lightTextPrimary),
          ),
        ),
      ],
    );
  }

  void _showAddCostDialog(
    BuildContext context,
    String moId,
    bool isArabic,
    AppLocalizations loc,
  ) {
    final amountController = TextEditingController();
    final descController = TextEditingController();
    CostCategory category = CostCategory.rawMaterial;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDlgState) => AlertDialog(
          title: Text(isArabic ? 'إضافة قيد تكلفة جديد' : 'New Cost Entry'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<CostCategory>(
                initialValue: category,
                decoration: InputDecoration(
                  labelText: isArabic ? 'تصنيف التكلفة' : 'Category',
                ),
                items: CostCategory.values.map((c) {
                  return DropdownMenuItem(
                    value: c,
                    child: Text(c.localized(isArabic)),
                  );
                }).toList(),
                onChanged: (val) {
                  if (val != null) setDlgState(() => category = val);
                },
              ),
              const SizedBox(height: 12),
              TextField(
                controller: amountController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: isArabic ? 'المبلغ (ج.م)' : 'Amount (EGP)',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: descController,
                decoration: InputDecoration(
                  labelText: isArabic ? 'الوصف / ملاحظة القيد' : 'Description',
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
                final amt =
                    double.tryParse(amountController.text.trim()) ?? 0.0;
                if (amt > 0) {
                  await context.read<CostingProvider>().addCostEntry(
                    moId: moId,
                    category: category,
                    amount: amt,
                    description: descController.text.trim(),
                  );
                  if (ctx.mounted) Navigator.of(ctx).pop();
                }
              },
              child: Text(loc.text('confirm')),
            ),
          ],
        ),
      ),
    );
  }
}
