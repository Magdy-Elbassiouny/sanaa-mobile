import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/localization/locale_provider.dart';
import '../../../core/theme/theme_provider.dart';
import '../../../core/utils/formatters.dart';
import '../../../domain/entities/manufacturing_order.dart';
import '../../../domain/entities/work_order.dart';
import '../../providers/manufacturing_provider.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/error_state_widget.dart';
import '../../widgets/furniflow_app_bar.dart';
import '../../widgets/furniflow_drawer.dart';
import '../../widgets/loading_skeleton.dart';
import '../../widgets/status_chip.dart';

class ManufacturingOrdersScreen extends StatefulWidget {
  final bool showBackButton;

  const ManufacturingOrdersScreen({super.key, this.showBackButton = true});

  @override
  State<ManufacturingOrdersScreen> createState() =>
      _ManufacturingOrdersScreenState();
}

class _ManufacturingOrdersScreenState extends State<ManufacturingOrdersScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ManufacturingProvider>().loadManufacturingOrders();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ManufacturingProvider>();
    final isDark = context.watch<ThemeProvider>().isDarkMode;
    final isArabic = context.watch<LocaleProvider>().isArabic;
    final loc = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: isDark
          ? AppColors.darkBackground
          : AppColors.lightBackground,
      drawer: const FurniFlowDrawer(),
      appBar: FurniFlowAppBar(
        title: loc.text('in_production'),
        showBackButton: widget.showBackButton,
      ),
      body: provider.isLoading
          ? Padding(
              padding: const EdgeInsets.all(16),
              child: LoadingSkeleton.list(count: 3, itemHeight: 180),
            )
          : provider.errorMessage != null
          ? Center(
              child: ErrorStateWidget(
                message: provider.errorMessage!,
                onRetry: () => provider.loadManufacturingOrders(),
              ),
            )
          : provider.manufacturingOrders.isEmpty
          ? EmptyStateWidget(
              icon: Icons.precision_manufacturing_outlined,
              title: isArabic
                  ? 'لا توجد أوامر تصنيع'
                  : 'No Manufacturing Orders',
              message: isArabic
                  ? 'لم يتم تشغيل أي أوامر تصنيع حالياً'
                  : 'No manufacturing orders currently in progress',
            )
          : ListView.separated(
              padding: EdgeInsets.only(
                left: 16,
                right: 16,
                top: 16,
                bottom: widget.showBackButton ? 16 : 96,
              ),
              itemCount: provider.manufacturingOrders.length,
              separatorBuilder: (context, index) => const SizedBox(height: 16),
              itemBuilder: (context, index) {
                final mo = provider.manufacturingOrders[index];
                return _buildMoCard(
                  context,
                  mo: mo,
                  isDark: isDark,
                  isArabic: isArabic,
                  loc: loc,
                );
              },
            ),
    );
  }

  Widget _buildMoCard(
    BuildContext context, {
    required ManufacturingOrder mo,
    required bool isDark,
    required bool isArabic,
    required AppLocalizations loc,
  }) {
    return Container(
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
          // MO Header
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.woodPillDark.withAlpha(60)
                  : AppColors.woodPillLight.withAlpha(60),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(AppDimensions.radiusMd),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.precision_manufacturing_rounded, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      mo.moNumber,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: isDark
                            ? AppColors.woodLight
                            : AppColors.woodPrimary,
                      ),
                    ),
                  ],
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (mo.isDelayed) ...[
                      StatusChip(
                        label: isArabic ? 'متأخر' : 'Delayed',
                        color: AppColors.statusRework,
                      ),
                      const SizedBox(width: 6),
                    ],
                    StatusChip.mo(mo.status, isArabic: isArabic),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  mo.product?.localizedName(isArabic) ?? 'منتج أمر التشغيل',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: isDark
                        ? AppColors.darkTextPrimary
                        : AppColors.lightTextPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  "${loc.text('quantity')}: ${mo.quantity} | ${loc.text('due_date')}: ${Formatters.date(mo.targetDate, isArabic: isArabic)}",
                  style: TextStyle(
                    fontSize: 12,
                    color: isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.lightTextSecondary,
                  ),
                ),
                const Divider(height: 20),

                // 6 Work Centers Routing
                Text(
                  isArabic
                      ? 'مراحل خط الإنتاج (Work Centers Routing):'
                      : 'Routing Steps:',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: isDark ? AppColors.woodLight : AppColors.woodPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                ...mo.workOrders.map((wo) {
                  return _buildWorkOrderStepTile(
                    context,
                    wo: wo,
                    isDark: isDark,
                    isArabic: isArabic,
                  );
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWorkOrderStepTile(
    BuildContext context, {
    required WorkOrder wo,
    required bool isDark,
    required bool isArabic,
  }) {
    Color stepColor;
    switch (wo.status) {
      case WorkOrderStatus.completed:
        stepColor = AppColors.statusCompleted;
        break;
      case WorkOrderStatus.inProgress:
        stepColor = AppColors.statusInProgress;
        break;
      case WorkOrderStatus.reworkRequired:
        stepColor = AppColors.statusRework;
        break;
      case WorkOrderStatus.pending:
        stepColor = isDark
            ? AppColors.darkTextSecondary
            : AppColors.lightTextSecondary;
        break;
    }

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkBackground : AppColors.lightBackground,
        borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
        border: Border.all(
          color: wo.status == WorkOrderStatus.inProgress
              ? stepColor
              : Colors.transparent,
        ),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 12,
            backgroundColor: stepColor.withAlpha(30),
            child: Text(
              wo.stepNumber.toString(),
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: stepColor,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  wo.workCenter.localized(isArabic),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: isDark
                        ? AppColors.darkTextPrimary
                        : AppColors.lightTextPrimary,
                  ),
                ),
                if (wo.assignedArtisan != null)
                  Text(
                    wo.assignedArtisan!,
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
          InkWell(
            onTap: () => _showAdvanceStepDialog(context, wo, isArabic),
            child: StatusChip.workOrder(wo.status, isArabic: isArabic),
          ),
        ],
      ),
    );
  }

  void _showAdvanceStepDialog(
    BuildContext context,
    WorkOrder wo,
    bool isArabic,
  ) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(wo.workCenter.localized(isArabic)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isArabic ? 'تحديث حالة مرحلة التشغيل:' : 'Update Step Status:',
            ),
            const SizedBox(height: 12),
            ...WorkOrderStatus.values.map((st) {
              return ListTile(
                title: Text(st.localized(isArabic)),
                trailing: wo.status == st
                    ? const Icon(Icons.check, color: AppColors.woodPrimary)
                    : null,
                onTap: () {
                  context.read<ManufacturingProvider>().advanceWorkOrder(
                    wo.id,
                    st,
                    wo.plannedHours,
                  );
                  Navigator.of(ctx).pop();
                },
              );
            }),
          ],
        ),
      ),
    );
  }
}
