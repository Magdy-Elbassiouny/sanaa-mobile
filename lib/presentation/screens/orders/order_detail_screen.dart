import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/localization/locale_provider.dart';
import '../../../core/theme/theme_provider.dart';
import '../../../core/utils/formatters.dart';
import '../../../domain/entities/order_bom.dart';
import '../../../domain/entities/order_item_specs.dart';
import '../../../domain/entities/sales_order.dart';
import '../../providers/sales_orders_provider.dart';
import '../../widgets/furniflow_app_bar.dart';
import '../../widgets/sanaa_card.dart';
import '../../widgets/status_badge.dart';
import '../../widgets/status_chip.dart';
import '../configurator/furniture_configurator_screen.dart';
import '../costing/bom_simulator_screen.dart';
import '../purchasing/purchasing_screen.dart';

class OrderDetailScreen extends StatefulWidget {
  final String orderId;

  const OrderDetailScreen({super.key, required this.orderId});

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  SalesOrder? _order;
  OrderItemSpecs? _specs;
  OrderBom? _approvedBom;
  Map<String, dynamic>? _materialAvailability;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadOrder();
  }

  Future<void> _loadOrder() async {
    final provider = context.read<SalesOrdersProvider>();
    final matches = provider.filteredOrders.where(
      (o) => o.id == widget.orderId,
    );
    SalesOrder? orderMatch = matches.isNotEmpty ? matches.first : null;
    if (orderMatch == null) {
      await provider.loadOrders();
      final freshMatches = provider.filteredOrders.where(
        (o) => o.id == widget.orderId,
      );
      orderMatch = freshMatches.isNotEmpty ? freshMatches.first : null;
    }

    final repo = provider.repository;
    final specs = await repo.getOrderItemSpecs(widget.orderId);
    final approvedBom = await repo.getApprovedOrderBom(widget.orderId);
    final availability = await repo.checkMaterialAvailability(widget.orderId);

    if (mounted) {
      setState(() {
        _order = orderMatch;
        _specs = specs;
        _approvedBom = approvedBom;
        _materialAvailability = availability;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeProvider>().isDarkMode;
    final isArabic = context.watch<LocaleProvider>().isArabic;
    final loc = AppLocalizations.of(context);

    if (_isLoading) {
      return Scaffold(
        appBar: FurniFlowAppBar(
          title: loc.text('order_id'),
          showBackButton: true,
        ),
        body: const Center(
          child: CircularProgressIndicator(color: AppColors.woodPrimary),
        ),
      );
    }

    if (_order == null) {
      return Scaffold(
        appBar: FurniFlowAppBar(
          title: loc.text('order_id'),
          showBackButton: true,
        ),
        body: Center(child: Text(loc.text('no_data'))),
      );
    }

    final order = _order!;

    return Scaffold(
      backgroundColor: isDark
          ? AppColors.darkBackground
          : AppColors.lightBackground,
      appBar: FurniFlowAppBar(title: order.orderNumber, showBackButton: true),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Status and Header Box
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
                border: Border.all(
                  color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        loc.text('status'),
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark
                              ? AppColors.darkTextSecondary
                              : AppColors.lightTextSecondary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      StatusBadge(status: order.status, isArabic: isArabic),
                    ],
                  ),
                  PopupMenuButton<OrderStatus>(
                    tooltip: loc.text('filter_status'),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: isDark
                              ? AppColors.woodLight
                              : AppColors.woodPrimary,
                        ),
                        borderRadius: BorderRadius.circular(
                          AppDimensions.radiusSm,
                        ),
                      ),
                      child: Row(
                        children: [
                          Text(
                            isArabic ? 'تحديث الحالة' : 'Update Status',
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
                            color: isDark
                                ? AppColors.woodLight
                                : AppColors.woodPrimary,
                          ),
                        ],
                      ),
                    ),
                    onSelected: (newStatus) async {
                      await context.read<SalesOrdersProvider>().updateStatus(
                        order.id,
                        newStatus,
                      );
                      await _loadOrder();
                    },
                    itemBuilder: (ctx) => OrderStatus.values.map((s) {
                      return PopupMenuItem(
                        value: s,
                        child: Text(s.localized(isArabic)),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Customer Details Card
            _buildSection(
              title: loc.text('customer'),
              isDark: isDark,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    order.customer?.name ?? '—',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: isDark
                          ? AppColors.darkTextPrimary
                          : AppColors.lightTextPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.phone_outlined, size: 16),
                      const SizedBox(width: 6),
                      Text(order.customer?.phone ?? '—'),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.location_on_outlined, size: 16),
                      const SizedBox(width: 6),
                      Text(order.customer?.city ?? '—'),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Order Items
            _buildSection(
              title: loc.text('product'),
              isDark: isDark,
              child: Column(
                children: order.items.map((item) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: isDark
                                ? AppColors.woodPillDark
                                : AppColors.woodPillLight,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            "${item.quantity}x",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                              color: isDark
                                  ? AppColors.woodLight
                                  : AppColors.woodPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.product?.localizedName(isArabic) ??
                                    'الصنف المطلوب',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                  color: isDark
                                      ? AppColors.darkTextPrimary
                                      : AppColors.lightTextPrimary,
                                ),
                              ),
                              if (item.customizationNotes != null &&
                                  item.customizationNotes!.isNotEmpty)
                                Text(
                                  item.customizationNotes!,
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
                          Formatters.currency(
                            item.subtotal,
                            isArabic: isArabic,
                          ),
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                            color: isDark
                                ? AppColors.darkTextPrimary
                                : AppColors.lightTextPrimary,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 16),

            // Custom Specifications Card
            _buildSpecsCard(context, order, isArabic, isDark),
            const SizedBox(height: 16),

            // BOM & Costing Card
            _buildBomCostingCard(context, order, isArabic, isDark),
            const SizedBox(height: 16),

            // Material Stock Availability & Shortage Card
            _buildMaterialsAvailabilityCard(context, order, isArabic, isDark),
            const SizedBox(height: 16),

            // Financial Summary
            _buildSection(
              title: loc.text('total_price'),
              isDark: isDark,
              child: Column(
                children: [
                  _priceRow(
                    label: loc.text('total_price'),
                    value: Formatters.currency(
                      order.totalAmount,
                      isArabic: isArabic,
                    ),
                    isDark: isDark,
                    isBold: true,
                  ),
                  const Divider(height: 16),
                  _priceRow(
                    label: loc.text('advance_paid'),
                    value: Formatters.currency(
                      order.advancePayment,
                      isArabic: isArabic,
                    ),
                    isDark: isDark,
                    color: AppColors.statusCompleted,
                  ),
                  const SizedBox(height: 6),
                  _priceRow(
                    label: loc.text('remaining_balance'),
                    value: Formatters.currency(
                      order.remainingBalance,
                      isArabic: isArabic,
                    ),
                    isDark: isDark,
                    color: AppColors.statusPending,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Timelines
            _buildSection(
              title: loc.text('due_date'),
              isDark: isDark,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isArabic ? 'تاريخ التسجيل' : 'Order Date',
                        style: TextStyle(
                          fontSize: 11,
                          color: isDark
                              ? AppColors.darkTextSecondary
                              : AppColors.lightTextSecondary,
                        ),
                      ),
                      Text(
                        Formatters.date(order.orderDate, isArabic: isArabic),
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        loc.text('due_date'),
                        style: TextStyle(
                          fontSize: 11,
                          color: isDark
                              ? AppColors.darkTextSecondary
                              : AppColors.lightTextSecondary,
                        ),
                      ),
                      Text(
                        Formatters.date(
                          order.promisedDeliveryDate,
                          isArabic: isArabic,
                        ),
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: isDark
                              ? AppColors.woodLight
                              : AppColors.woodPrimary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required bool isDark,
    required Widget child,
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
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: isDark ? AppColors.woodLight : AppColors.woodPrimary,
            ),
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  Widget _priceRow({
    required String label,
    required String value,
    required bool isDark,
    bool isBold = false,
    Color? color,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            color: isDark
                ? AppColors.darkTextPrimary
                : AppColors.lightTextPrimary,
          ),
        ),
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

  Widget _buildSpecsCard(
    BuildContext context,
    SalesOrder order,
    bool isArabic,
    bool isDark,
  ) {
    return SanaaCard(
      title: isArabic ? 'مواصفات الموديل المخصصة' : 'Custom Product Specs',
      trailing: TextButton.icon(
        onPressed: () async {
          final changed = await Navigator.of(context).push<bool>(
            MaterialPageRoute(
              builder: (_) => FurnitureConfiguratorScreen(
                orderId: order.id,
                orderNumber: order.orderNumber,
                productId: order.items.isNotEmpty ? order.items.first.productId : null,
              ),
            ),
          );
          if (changed == true) _loadOrder();
        },
        icon: const Icon(Icons.edit_note_rounded, size: 16),
        label: Text(isArabic ? 'تخصيص' : 'Configure'),
      ),
      child: _specs == null
          ? Text(
              isArabic
                  ? 'لم يتم تسجيل مواصفات مخصصة — اضغط "تخصيص" لتحديد الأبعاد والخامات'
                  : 'No custom specs saved — tap "Configure" to set dimensions and timber',
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _specBadge(
                      Icons.straighten_rounded,
                      '${_specs!.lengthCm.toStringAsFixed(0)} × ${_specs!.widthCm.toStringAsFixed(0)} × ${_specs!.heightCm.toStringAsFixed(0)} سم',
                    ),
                    const SizedBox(width: 8),
                    _specBadge(
                      Icons.square_foot_rounded,
                      '${(_specs!.surfaceAreaCm2 / 10000.0).toStringAsFixed(2)} م²',
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  '${isArabic ? "الخشب:" : "Wood:"} ${_specs!.woodType}',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 4),
                Text(
                  '${isArabic ? "الدهان:" : "Finish:"} ${_specs!.colorFinish}',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                ),
                if (_specs!.fabric != null && _specs!.fabric!.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    '${isArabic ? "القماش:" : "Fabric:"} ${_specs!.fabric!}',
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                  ),
                ],
              ],
            ),
    );
  }

  Widget _specBadge(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.primary.withAlpha(20),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.primary),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBomCostingCard(
    BuildContext context,
    SalesOrder order,
    bool isArabic,
    bool isDark,
  ) {
    return SanaaCard(
      title: isArabic ? 'مقايسة الـ BOM وحساب التكاليف' : 'BOM Costing & Pricing',
      trailing: TextButton.icon(
        onPressed: () async {
          await Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => BomSimulatorScreen(
                orderId: order.id,
                orderNumber: order.orderNumber,
                productId: order.items.isNotEmpty ? order.items.first.productId : null,
              ),
            ),
          );
          _loadOrder();
        },
        icon: const Icon(Icons.calculate_outlined, size: 16),
        label: Text(isArabic ? 'محاكي التكاليف' : 'Simulator'),
      ),
      child: _approvedBom == null
          ? Text(
              isArabic
                  ? 'لم يتم اعتماد مقايسة BOM بعد — اضغط "محاكي التكاليف" لمحاكاة واعتماد المقايسة'
                  : 'No approved BOM — open Simulator to test and approve costing',
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            )
          : Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.verified_rounded, size: 16, color: AppColors.success),
                        const SizedBox(width: 6),
                        Text(
                          isArabic ? 'إصدار المقايسة المعتمد v${_approvedBom!.version}' : 'Approved BOM v${_approvedBom!.version}',
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    Text(
                      _approvedBom!.totalCost.format(locale: isArabic ? 'ar' : 'en'),
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const Divider(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      isArabic ? 'سعر البيع المقترح للمصنع:' : 'Suggested Factory Price:',
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                    Text(
                      _approvedBom!.suggestedPrice.format(locale: isArabic ? 'ar' : 'en'),
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: AppColors.success,
                      ),
                    ),
                  ],
                ),
              ],
            ),
    );
  }

  Widget _buildMaterialsAvailabilityCard(
    BuildContext context,
    SalesOrder order,
    bool isArabic,
    bool isDark,
  ) {
    final items = (_materialAvailability?['items'] as List<dynamic>?)
            ?.cast<Map<String, dynamic>>() ??
        [];
    final hasShortage = _materialAvailability?['hasShortage'] == true;

    return SanaaCard(
      title: isArabic ? 'جاهزية الخامات بالمخزن' : 'Stock Availability',
      trailing: StatusChip(
        label: hasShortage
            ? (isArabic ? 'يوجد عجز' : 'Shortage')
            : (isArabic ? 'الخامات متوفرة' : 'Available'),
        color: hasShortage ? AppColors.error : AppColors.success,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (items.isEmpty)
            Text(
              isArabic
                  ? 'لا توجد بنود خامات مرتبطة أو لم يتم إنشاء مقايسة بعد'
                  : 'No materials required or BOM not yet generated',
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            )
          else ...[
            ...items.map((item) {
              final status = item['status'] as String? ?? 'available';
              final isItemShortage = status != 'available';
              final matName = item['material_name'] as String? ?? '';
              final requiredQty = (item['required_quantity'] as num?)?.toDouble() ?? 0.0;
              final available = (item['available_stock'] as num?)?.toDouble() ?? 0.0;
              final unit = item['unit'] as String? ?? '';

              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4.0),
                child: Row(
                  children: [
                    Icon(
                      isItemShortage ? Icons.warning_amber_rounded : Icons.check_circle_outline_rounded,
                      size: 16,
                      color: isItemShortage ? AppColors.error : AppColors.success,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        matName,
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                      ),
                    ),
                    Text(
                      'مطلوب: $requiredQty | متاح: $available $unit',
                      style: TextStyle(
                        fontSize: 11,
                        color: isItemShortage ? AppColors.error : Colors.grey,
                        fontWeight: isItemShortage ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                  ],
                ),
              );
            }),
            if (hasShortage) ...[
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const PurchasingScreen()),
                  );
                },
                icon: const Icon(Icons.add_shopping_cart_rounded, size: 16),
                label: Text(
                  isArabic ? 'إصدار طلب شراء لتغطية العجز' : 'Create Purchase Request',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.error,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}
