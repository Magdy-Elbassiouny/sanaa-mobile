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
import '../../widgets/empty_state_widget.dart';
import '../../widgets/error_state_widget.dart';
import '../../widgets/furniflow_app_bar.dart';
import '../../widgets/furniflow_drawer.dart';
import '../../widgets/loading_skeleton.dart';
import '../../widgets/sanaa_card.dart';
import '../../widgets/status_chip.dart';
import 'create_order_screen.dart';
import 'order_detail_screen.dart';

class OrdersListScreen extends StatefulWidget {
  final bool showBackButton;

  const OrdersListScreen({super.key, this.showBackButton = true});

  @override
  State<OrdersListScreen> createState() => _OrdersListScreenState();
}

class _OrdersListScreenState extends State<OrdersListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SalesOrdersProvider>().loadOrders();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SalesOrdersProvider>();
    final isDark = context.watch<ThemeProvider>().isDarkMode;
    final isArabic = context.watch<LocaleProvider>().isArabic;
    final loc = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: isDark
          ? AppColors.darkBackground
          : AppColors.lightBackground,
      drawer: const FurniFlowDrawer(),
      appBar: FurniFlowAppBar(
        title: loc.text('total_orders'),
        showBackButton: widget.showBackButton,
      ),
      floatingActionButton: Container(
        margin: EdgeInsets.only(bottom: widget.showBackButton ? 0 : 72),
        child: FloatingActionButton(
          backgroundColor: isDark
              ? AppColors.darkButtonBg
              : AppColors.lightButtonBg,
          foregroundColor: isDark
              ? AppColors.darkButtonFg
              : AppColors.lightButtonFg,
          onPressed: () async {
            final ordersProvider = context.read<SalesOrdersProvider>();
            final res = await Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const CreateOrderScreen()),
            );
            if (res == true) {
              ordersProvider.loadOrders();
            }
          },
          child: const Icon(Icons.add),
        ),
      ),
      body: Column(
        children: [
          // Search & Filter Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Column(
              children: [
                TextField(
                  onChanged: (q) => provider.setSearchQuery(q),
                  decoration: InputDecoration(
                    hintText: loc.text('search_orders'),
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: provider.searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () => provider.setSearchQuery(''),
                          )
                        : null,
                  ),
                ),
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _filterChip(
                        label: loc.text('view_all'),
                        selected: provider.selectedStatusFilter == null,
                        onTap: () => provider.setStatusFilter(null),
                        isDark: isDark,
                      ),
                      const SizedBox(width: 6),
                      ...OrderStatus.values.map((status) {
                        return Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: _filterChip(
                            label: status.localized(isArabic),
                            selected: provider.selectedStatusFilter == status,
                            onTap: () => provider.setStatusFilter(status),
                            isDark: isDark,
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Orders List
          Expanded(
            child: provider.isLoading
                ? Padding(
                    padding: const EdgeInsets.all(16),
                    child: LoadingSkeleton.list(count: 4, itemHeight: 110),
                  )
                : provider.errorMessage != null
                ? Center(
                    child: ErrorStateWidget(
                      message: provider.errorMessage!,
                      onRetry: () => provider.loadOrders(),
                    ),
                  )
                : provider.filteredOrders.isEmpty
                ? EmptyStateWidget(
                    icon: Icons.receipt_long_outlined,
                    title: isArabic ? 'لا توجد طلبيات' : 'No Orders Found',
                    message: provider.searchQuery.isNotEmpty
                        ? (isArabic
                            ? 'لا توجد طلبيات مطابقة للبحث'
                            : 'No orders match your search criteria')
                        : (isArabic
                            ? 'لم يتم تسجيل أي طلبية بعد في الورشة'
                            : 'No manufacturing orders registered yet'),
                    actionLabel: provider.searchQuery.isEmpty
                        ? (isArabic ? 'إضافة طلب جديد' : 'New Order')
                        : null,
                    onAction: provider.searchQuery.isEmpty
                        ? () async {
                            final res = await Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const CreateOrderScreen(),
                              ),
                            );
                            if (res == true) {
                              provider.loadOrders();
                            }
                          }
                        : null,
                  )
                : ListView.separated(
                    padding: EdgeInsets.only(
                      left: 16,
                      right: 16,
                      top: 16,
                      bottom: widget.showBackButton ? 16 : 96,
                    ),
                    itemCount: provider.filteredOrders.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final order = provider.filteredOrders[index];
                      return _buildOrderCard(
                        context,
                        order: order,
                        isDark: isDark,
                        isArabic: isArabic,
                        loc: loc,
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _filterChip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
    required bool isDark,
  }) {
    final bgColor = selected
        ? (isDark ? AppColors.woodLight : AppColors.woodPrimary)
        : (isDark ? AppColors.darkSurface : AppColors.lightSurface);
    final fgColor = selected
        ? (isDark ? AppColors.darkBackground : Colors.white)
        : (isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
          border: Border.all(
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: fgColor,
          ),
        ),
      ),
    );
  }

  Widget _buildOrderCard(
    BuildContext context, {
    required SalesOrder order,
    required bool isDark,
    required bool isArabic,
    required AppLocalizations loc,
  }) {
    return SanaaCard(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => OrderDetailScreen(orderId: order.id),
          ),
        );
      },
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                order.orderNumber,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: isDark ? AppColors.woodLight : AppColors.woodPrimary,
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (order.isDelayed) ...[
                    StatusChip(
                      label: isArabic ? 'متأخر' : 'Delayed',
                      color: AppColors.statusRework,
                    ),
                    const SizedBox(width: 6),
                  ],
                  StatusChip.order(order.status, isArabic: isArabic),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            order.customer?.name ?? loc.text('customer'),
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: isDark
                  ? AppColors.darkTextPrimary
                  : AppColors.lightTextPrimary,
            ),
          ),
          if (order.customer?.city != null)
            Text(
              order.customer!.city,
              style: TextStyle(
                fontSize: 12,
                color: isDark
                    ? AppColors.darkTextSecondary
                    : AppColors.lightTextSecondary,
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
                    loc.text('total_price'),
                    style: TextStyle(
                      fontSize: 11,
                      color: isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.lightTextSecondary,
                    ),
                  ),
                  Text(
                    Formatters.currency(
                      order.totalAmount,
                      isArabic: isArabic,
                    ),
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: isDark
                          ? AppColors.darkTextPrimary
                          : AppColors.lightTextPrimary,
                    ),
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
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: isDark
                          ? AppColors.darkTextPrimary
                          : AppColors.lightTextPrimary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
