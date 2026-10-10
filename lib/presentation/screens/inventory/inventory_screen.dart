import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/localization/locale_provider.dart';
import '../../../core/theme/theme_provider.dart';
import '../../../core/utils/formatters.dart';
import '../../../domain/entities/raw_material.dart';
import '../../../domain/entities/stock_move.dart';
import '../../providers/inventory_provider.dart';
import '../../widgets/furniflow_app_bar.dart';
import '../../widgets/furniflow_drawer.dart';

class InventoryScreen extends StatefulWidget {
  final bool showBackButton;

  const InventoryScreen({super.key, this.showBackButton = true});

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<InventoryProvider>().loadInventory();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<InventoryProvider>();
    final isDark = context.watch<ThemeProvider>().isDarkMode;
    final isArabic = context.watch<LocaleProvider>().isArabic;
    final loc = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: isDark
          ? AppColors.darkBackground
          : AppColors.lightBackground,
      drawer: const FurniFlowDrawer(),
      appBar: FurniFlowAppBar(
        title: loc.text('inventory_status'),
        showBackButton: widget.showBackButton,
      ),
      body: provider.isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.woodPrimary),
            )
          : provider.materials.isEmpty
          ? Center(child: Text(loc.text('no_data')))
          : ListView.separated(
              padding: EdgeInsets.only(
                left: 16,
                right: 16,
                top: 16,
                bottom: widget.showBackButton ? 16 : 96,
              ),
              itemCount: provider.materials.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final mat = provider.materials[index];
                return _buildMaterialCard(
                  context,
                  material: mat,
                  isDark: isDark,
                  isArabic: isArabic,
                  loc: loc,
                );
              },
            ),
    );
  }

  Widget _buildMaterialCard(
    BuildContext context, {
    required RawMaterial material,
    required bool isDark,
    required bool isArabic,
    required AppLocalizations loc,
  }) {
    final isLowStock = material.isBelowMinThreshold;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
        border: Border.all(
          color: isLowStock
              ? AppColors.statusPending
              : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
          width: isLowStock ? 1.5 : 1.0,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                material.code,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: isDark ? AppColors.woodLight : AppColors.woodPrimary,
                ),
              ),
              if (isLowStock)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.statusPending.withAlpha(20),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    isArabic ? 'تحت حد الطلب' : 'Low Stock',
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: AppColors.statusPending,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            material.localizedName(isArabic),
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: isDark
                  ? AppColors.darkTextPrimary
                  : AppColors.lightTextPrimary,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    loc.text('stock_level'),
                    style: TextStyle(
                      fontSize: 11,
                      color: isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.lightTextSecondary,
                    ),
                  ),
                  Text(
                    "${material.currentStock} ${material.unit}",
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: isLowStock
                          ? AppColors.statusPending
                          : (isDark
                                ? AppColors.darkTextPrimary
                                : AppColors.lightTextPrimary),
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    loc.text('cost_per_unit'),
                    style: TextStyle(
                      fontSize: 11,
                      color: isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.lightTextSecondary,
                    ),
                  ),
                  Text(
                    Formatters.currency(
                      material.averageCost,
                      isArabic: isArabic,
                    ),
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: isDark
                          ? AppColors.darkTextPrimary
                          : AppColors.lightTextPrimary,
                    ),
                  ),
                ],
              ),
              IconButton.outlined(
                tooltip: loc.text('adjust_stock'),
                icon: const Icon(Icons.swap_horiz_rounded, size: 20),
                onPressed: () =>
                    _showAdjustStockDialog(context, material, isArabic, loc),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showAdjustStockDialog(
    BuildContext context,
    RawMaterial mat,
    bool isArabic,
    AppLocalizations loc,
  ) {
    final qtyController = TextEditingController(text: '1.0');
    StockMoveType selectedType = StockMoveType.inboundReceipt;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDlgState) => AlertDialog(
          title: Text(mat.localizedName(isArabic)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<StockMoveType>(
                initialValue: selectedType,
                decoration: InputDecoration(
                  labelText: isArabic ? 'نوع الحركة' : 'Move Type',
                ),
                items: StockMoveType.values.map((t) {
                  return DropdownMenuItem(
                    value: t,
                    child: Text(t.localized(isArabic)),
                  );
                }).toList(),
                onChanged: (val) {
                  if (val != null) setDlgState(() => selectedType = val);
                },
              ),
              const SizedBox(height: 12),
              TextField(
                controller: qtyController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: "${loc.text('quantity')} (${mat.unit})",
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
                final qty = double.tryParse(qtyController.text.trim()) ?? 0.0;
                if (qty > 0) {
                  await context.read<InventoryProvider>().adjustStock(
                    materialId: mat.id,
                    moveType: selectedType,
                    quantity: qty,
                    costPerUnit: mat.averageCost,
                    recordedBy: 'أمين مخزن دمياط',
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
