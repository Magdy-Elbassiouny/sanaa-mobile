import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/localization/locale_provider.dart';
import '../../../core/theme/theme_provider.dart';
import '../../../core/utils/formatters.dart';
import '../../../domain/entities/sales_order.dart';
import '../../providers/sales_orders_provider.dart';
import '../../widgets/furniflow_app_bar.dart';
import '../../widgets/status_badge.dart';

class OrderDetailScreen extends StatefulWidget {
  final String orderId;

  const OrderDetailScreen({super.key, required this.orderId});

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  SalesOrder? _order;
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
    if (matches.isNotEmpty) {
      setState(() {
        _order = matches.first;
        _isLoading = false;
      });
    } else {
      await provider.loadOrders();
      final freshMatches = provider.filteredOrders.where(
        (o) => o.id == widget.orderId,
      );
      setState(() {
        _order = freshMatches.isNotEmpty ? freshMatches.first : null;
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
}
