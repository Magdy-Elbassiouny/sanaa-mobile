import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/localization/locale_provider.dart';
import '../../../domain/entities/order_bom.dart';
import '../../providers/bom_simulator_provider.dart';
import '../../providers/user_role_provider.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/error_state_widget.dart';
import '../../widgets/loading_skeleton.dart';
import '../../widgets/sanaa_card.dart';

class BomSimulatorScreen extends StatefulWidget {
  final String orderId;
  final String? orderNumber;
  final String? productId;

  const BomSimulatorScreen({
    super.key,
    required this.orderId,
    this.orderNumber,
    this.productId,
  });

  @override
  State<BomSimulatorScreen> createState() => _BomSimulatorScreenState();
}

class _BomSimulatorScreenState extends State<BomSimulatorScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<BomSimulatorProvider>().loadForOrder(
            widget.orderId,
            productId: widget.productId,
          );
    });
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = context.watch<LocaleProvider>().isArabic;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final provider = context.watch<BomSimulatorProvider>();
    final userRole = context.watch<UserRoleProvider>().currentRole;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.orderNumber != null
              ? (isArabic
                  ? 'محاكي تكاليف الطلب ${widget.orderNumber}'
                  : 'Cost Simulator: ${widget.orderNumber}')
              : (isArabic ? 'محاكي التكاليف ومقايسة الـ BOM' : 'BOM & Cost Simulator'),
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
      ),
      body: Builder(
        builder: (context) {
          if (provider.isLoading && provider.selectedBom == null) {
            return const LoadingSkeleton(cardCount: 4);
          }

          if (provider.errorMessage != null && provider.selectedBom == null) {
            return ErrorStateWidget(
              message: provider.errorMessage!,
              onRetry: () => provider.loadForOrder(widget.orderId, productId: widget.productId),
            );
          }

          final selectedBom = provider.selectedBom;
          if (selectedBom == null) {
            return EmptyStateWidget(
              icon: Icons.calculate_outlined,
              title: isArabic ? 'لا توجد مقايسة تكاليف' : 'No BOM Costing',
              subtitle: isArabic
                  ? 'يرجى تهيئة مواصفات الطلب أولاً لتوليد مقايسة BOM'
                  : 'Please configure specs first to generate BOM',
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 1. Version Switcher & Approval Badge
                _buildVersionsCard(context, provider, isArabic, isDark),
                const SizedBox(height: 16),

                // 2. Main Financial KPI Card
                _buildFinancialKpiCard(context, provider, isArabic, isDark),
                const SizedBox(height: 16),

                // 3. Interactive Parameter Tweaks (Live simulation without saving)
                _buildInteractiveSlidersCard(context, provider, isArabic, isDark),
                const SizedBox(height: 16),

                // 4. Scaled BOM Line Items Table
                _buildBomItemsCard(context, provider, isArabic, isDark),
                const SizedBox(height: 24),

                // 5. Action Buttons (Save as new version, Approve)
                _buildActionButtons(context, provider, userRole.canApproveBoms, isArabic),
                const SizedBox(height: 32),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildVersionsCard(
    BuildContext context,
    BomSimulatorProvider provider,
    bool isArabic,
    bool isDark,
  ) {
    return SanaaCard(
      title: isArabic ? 'إصدارات المقايسة والتسعير' : 'BOM Versions',
      trailing: provider.selectedBom?.isApproved == true
          ? Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.success.withAlpha(30),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.success),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.lock_rounded, size: 14, color: AppColors.success),
                  const SizedBox(width: 4),
                  Text(
                    isArabic ? 'معتمد ومغلق' : 'Approved & Locked',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AppColors.success,
                    ),
                  ),
                ],
              ),
            )
          : Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.orange.withAlpha(30),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                isArabic ? 'مسودة محاكاة' : 'Simulation Draft',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.orange,
                ),
              ),
            ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: provider.boms.map((bom) {
              final isSelected = bom.id == provider.selectedBom?.id;
              return ChoiceChip(
                label: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('v${bom.version}'),
                    if (bom.isApproved) ...[
                      const SizedBox(width: 4),
                      const Icon(Icons.check_circle, size: 14, color: AppColors.success),
                    ],
                  ],
                ),
                selected: isSelected,
                onSelected: (_) => provider.selectVersion(bom),
                selectedColor: AppColors.primary.withAlpha(40),
              );
            }).toList(),
          ),
          if (provider.selectedBom?.approvedBy != null) ...[
            const SizedBox(height: 8),
            Text(
              isArabic
                  ? 'تم الاعتماد بواسطة: ${provider.selectedBom!.approvedBy} في ${provider.selectedBom!.approvedAt?.toString().substring(0, 10)}'
                  : 'Approved by: ${provider.selectedBom!.approvedBy} on ${provider.selectedBom!.approvedAt?.toString().substring(0, 10)}',
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildFinancialKpiCard(
    BuildContext context,
    BomSimulatorProvider provider,
    bool isArabic,
    bool isDark,
  ) {
    return SanaaCard(
      title: isArabic ? 'هيكل التكاليف وسعر البيع المقترح' : 'Cost Breakdown & Suggested Price',
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _buildFinancialMetricTile(
                  isArabic ? 'إجمالي التكلفة التقديرية' : 'Total Estimated Cost',
                  provider.liveTotalCost.format(locale: isArabic ? 'ar' : 'en'),
                  AppColors.primary,
                  Icons.account_balance_wallet_rounded,
                  isDark,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildFinancialMetricTile(
                  isArabic ? 'سعر البيع المقترح' : 'Suggested Selling Price',
                  provider.liveSuggestedPrice.format(locale: isArabic ? 'ar' : 'en'),
                  AppColors.success,
                  Icons.sell_rounded,
                  isDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isDark ? Colors.grey.shade900 : Colors.grey.shade100,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              children: [
                _buildCostRow(
                  isArabic ? 'تكلفة الخامات (مع الهالك)' : 'Materials Cost (w/ scrap)',
                  provider.liveMaterialsCost.format(locale: isArabic ? 'ar' : 'en'),
                ),
                const Divider(height: 12),
                _buildCostRow(
                  isArabic
                      ? 'تكلفة العمالة (${provider.laborHours.toStringAsFixed(0)} س × ${provider.laborRatePerHour.format(locale: isArabic ? 'ar' : 'en')})'
                      : 'Labor Cost (${provider.laborHours.toStringAsFixed(0)}h × ${provider.laborRatePerHour.format(locale: isArabic ? 'ar' : 'en')})',
                  provider.liveLaborCost.format(locale: isArabic ? 'ar' : 'en'),
                ),
                const Divider(height: 12),
                _buildCostRow(
                  isArabic
                      ? 'المصاريف الإدارية والتشغيلية (${provider.overheadPercent.toStringAsFixed(0)}%)'
                      : 'Factory Overhead (${provider.overheadPercent.toStringAsFixed(0)}%)',
                  provider.liveOverheadCost.format(locale: isArabic ? 'ar' : 'en'),
                ),
                const Divider(height: 12),
                _buildCostRow(
                  isArabic
                      ? 'هامش الربح المستهدف (${provider.targetMarginPercent.toStringAsFixed(0)}%)'
                      : 'Target Profit Margin (${provider.targetMarginPercent.toStringAsFixed(0)}%)',
                  provider.liveEstimatedProfit.format(locale: isArabic ? 'ar' : 'en'),
                  isBold: true,
                  color: AppColors.success,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFinancialMetricTile(
    String label,
    String value,
    Color color,
    IconData icon,
    bool isDark,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withAlpha(20),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withAlpha(60)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(fontSize: 11, color: isDark ? Colors.grey.shade300 : Colors.grey.shade700),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCostRow(
    String label,
    String value, {
    bool isBold = false,
    Color? color,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 13,
            fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildInteractiveSlidersCard(
    BuildContext context,
    BomSimulatorProvider provider,
    bool isArabic,
    bool isDark,
  ) {
    return SanaaCard(
      title: isArabic ? 'معاملات المحاكاة الحية' : 'Live Simulator Overrides',
      subtitle: isArabic
          ? 'تعديل المعاملات يحسب التكاليف والأرباح فوراً دون حفظ'
          : 'Adjust variables to simulate margins instantly without saving',
      child: Column(
        children: [
          // 1. Waste Factor %
          _buildSliderRow(
            label: isArabic ? 'نسبة هالك الأخشاب والخامات' : 'Scrap / Waste Factor',
            valueText: '${provider.wastePercent.toStringAsFixed(1)}%',
            value: provider.wastePercent,
            min: 0.0,
            max: 30.0,
            onChanged: (val) => provider.updateWastePercent(val),
          ),
          const SizedBox(height: 8),

          // 2. Labor Hours
          _buildSliderRow(
            label: isArabic ? 'ساعات التشغيل بالعنابر' : 'Shop-floor Labor Hours',
            valueText: '${provider.laborHours.toStringAsFixed(0)} ساعة',
            value: provider.laborHours,
            min: 2.0,
            max: 120.0,
            onChanged: (val) => provider.updateLaborHours(val),
          ),
          const SizedBox(height: 8),

          // 3. Overhead %
          _buildSliderRow(
            label: isArabic ? 'نسبة المصاريف الإدارية' : 'Factory Overhead %',
            valueText: '${provider.overheadPercent.toStringAsFixed(0)}%',
            value: provider.overheadPercent,
            min: 0.0,
            max: 40.0,
            onChanged: (val) => provider.updateOverheadPercent(val),
          ),
          const SizedBox(height: 8),

          // 4. Target Margin %
          _buildSliderRow(
            label: isArabic ? 'هامش الربح المستهدف' : 'Target Gross Margin %',
            valueText: '${provider.targetMarginPercent.toStringAsFixed(0)}%',
            value: provider.targetMarginPercent,
            min: 10.0,
            max: 60.0,
            activeColor: AppColors.success,
            onChanged: (val) => provider.updateTargetMarginPercent(val),
          ),
        ],
      ),
    );
  }

  Widget _buildSliderRow({
    required String label,
    required String valueText,
    required double value,
    required double min,
    required double max,
    required ValueChanged<double> onChanged,
    Color? activeColor,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontSize: 12)),
            Text(valueText, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
          ],
        ),
        SliderTheme(
          data: SliderThemeData(
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
            overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
            trackHeight: 3,
            activeTrackColor: activeColor ?? AppColors.primary,
          ),
          child: Slider(
            value: value.clamp(min, max),
            min: min,
            max: max,
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }

  Widget _buildBomItemsCard(
    BuildContext context,
    BomSimulatorProvider provider,
    bool isArabic,
    bool isDark,
  ) {
    final items = provider.selectedBom?.items ?? [];

    return SanaaCard(
      title: isArabic ? 'تفاصيل بنود الخامات المسحوبة' : 'Scaled BOM Line Items',
      child: Column(
        children: items.map((item) {
          final scalingName = isArabic
              ? (item.scalingType == BomScalingType.surfaceArea
                  ? 'حسب المسطح'
                  : (item.scalingType == BomScalingType.fabric ? 'تنجيد' : 'ثابت'))
              : item.scalingType.name;

          return Padding(
            padding: const EdgeInsets.only(bottom: 8.0),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isDark ? Colors.grey.shade900 : Colors.grey.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.withAlpha(40)),
              ),
              child: Row(
                children: [
                  Expanded(
                    flex: 4,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.localizedName(isArabic),
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '$scalingName • ${item.finalQuantity.toStringAsFixed(2)} ${item.unit}',
                          style: const TextStyle(fontSize: 11, color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    flex: 3,
                    child: Text(
                      item.lineCost.format(locale: isArabic ? 'ar' : 'en'),
                      textAlign: TextAlign.end,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildActionButtons(
    BuildContext context,
    BomSimulatorProvider provider,
    bool canApprove,
    bool isArabic,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Save as New Version Button
        OutlinedButton.icon(
          onPressed: provider.isLoading ? null : () => _handleSaveNewVersion(provider, isArabic),
          icon: const Icon(Icons.copy_rounded),
          label: Text(
            isArabic ? 'حفظ التعديلات كإصدار جديد (v+1)' : 'Save as New Version',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        ),
        const SizedBox(height: 10),

        // Approve Button (only Owner / Manager)
        if (canApprove && provider.selectedBom?.isApproved != true)
          FilledButton.icon(
            onPressed: provider.isLoading ? null : () => _handleApprove(provider, isArabic),
            icon: const Icon(Icons.verified_rounded),
            label: Text(
              isArabic ? 'اعتماد وإغلاق هذا الإصدار للمصنع' : 'Approve & Lock this Version',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.success,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
          ),
      ],
    );
  }

  Future<void> _handleSaveNewVersion(
    BomSimulatorProvider provider,
    bool isArabic,
  ) async {
    final success = await provider.saveAsNewVersion();
    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isArabic
                ? 'تم حفظ الإصدار الجديد بنجاح'
                : 'New BOM version saved successfully',
          ),
          backgroundColor: AppColors.success,
        ),
      );
    }
  }

  Future<void> _handleApprove(
    BomSimulatorProvider provider,
    bool isArabic,
  ) async {
    final success = await provider.approveVersion(
      approverName: 'الحاج مجدي',
      approverRole: 'Factory Manager',
      note: 'معتمد للتنفيذ ومربوط بأمر التشغيل',
    );
    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isArabic
                ? 'تم اعتماد المقايسة وتحديث التكلفة التقديرية لأمر التشغيل'
                : 'BOM approved and MO estimated cost updated',
          ),
          backgroundColor: AppColors.success,
        ),
      );
    }
  }
}
