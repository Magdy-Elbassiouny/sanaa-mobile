import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/localization/locale_provider.dart';
import '../../../core/utils/id_generator.dart';
import '../../../domain/entities/money.dart';
import '../../../domain/entities/purchase_request.dart';
import '../../../domain/entities/raw_material.dart';
import '../../../domain/entities/supplier.dart';
import '../../providers/inventory_provider.dart';
import '../../providers/purchasing_provider.dart';
import '../../providers/user_role_provider.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/error_state_widget.dart';
import '../../widgets/loading_skeleton.dart';
import '../../widgets/sanaa_card.dart';
import '../../widgets/status_chip.dart';

class PurchasingScreen extends StatefulWidget {
  const PurchasingScreen({super.key});

  @override
  State<PurchasingScreen> createState() => _PurchasingScreenState();
}

class _PurchasingScreenState extends State<PurchasingScreen> {
  PurchaseRequestStatus? _selectedFilter;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PurchasingProvider>().loadPurchasingData();
      context.read<InventoryProvider>().loadInventory();
    });
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = context.watch<LocaleProvider>().isArabic;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final provider = context.watch<PurchasingProvider>();
    final userRole = context.watch<UserRoleProvider>().currentRole;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isArabic ? 'المشتريات وتوريد الخامات' : 'Purchasing & Requisitions',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: isArabic ? 'تحديث' : 'Refresh',
            onPressed: () => provider.loadPurchasingData(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showCreatePrDialog(context, provider, isArabic),
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add_shopping_cart_rounded, color: Colors.white),
        label: Text(
          isArabic ? 'طلب شراء جديد' : 'New Request',
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: Builder(
        builder: (context) {
          if (provider.isLoading && provider.purchaseRequests.isEmpty) {
            return const LoadingSkeleton(cardCount: 4);
          }

          if (provider.errorMessage != null && provider.purchaseRequests.isEmpty) {
            return ErrorStateWidget(
              message: provider.errorMessage!,
              onRetry: () => provider.loadPurchasingData(),
            );
          }

          final allPrs = provider.purchaseRequests;
          final filteredPrs = _selectedFilter == null
              ? allPrs
              : allPrs.where((pr) => pr.status == _selectedFilter).toList();

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 1. KPI Summary Card
                _buildSummaryCard(context, provider, isArabic, isDark),
                const SizedBox(height: 16),

                // 2. Status Filter Chips
                _buildFilterChips(context, isArabic),
                const SizedBox(height: 16),

                // 3. Purchase Requests List
                if (filteredPrs.isEmpty)
                  EmptyStateWidget(
                    icon: Icons.receipt_long_outlined,
                    title: isArabic ? 'لا توجد طلبات شراء' : 'No Purchase Requests',
                    message: isArabic
                        ? 'لم يتم العثور على طلبات شراء مطابقة للتصفية الحالية'
                        : 'No requests match the selected status',
                  )
                else
                  ...filteredPrs.map((pr) => _buildPrCard(
                        context,
                        pr,
                        provider,
                        userRole.canManageInventory,
                        isArabic,
                        isDark,
                      )),
                const SizedBox(height: 80),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSummaryCard(
    BuildContext context,
    PurchasingProvider provider,
    bool isArabic,
    bool isDark,
  ) {
    final prs = provider.purchaseRequests;
    final totalValue = prs.fold(Money.zero, (sum, pr) => sum + pr.totalEstimatedCost);
    final pendingCount = provider.pendingApprovalRequests.length;

    return SanaaCard(
      title: isArabic ? 'مؤشرات حركة المشتريات' : 'Purchasing Overview',
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildSummaryMetric(
            isArabic ? 'إجمالي الطلبات' : 'Total Requests',
            prs.length.toString(),
            AppColors.primary,
            Icons.receipt_rounded,
          ),
          _buildSummaryMetric(
            isArabic ? 'بانتظار الاعتماد' : 'Pending Approval',
            pendingCount.toString(),
            pendingCount > 0 ? Colors.orange : AppColors.success,
            Icons.pending_actions_rounded,
          ),
          _buildSummaryMetric(
            isArabic ? 'القيمة الإجمالية' : 'Total Requisition',
            totalValue.format(locale: isArabic ? 'ar' : 'en'),
            AppColors.success,
            Icons.account_balance_wallet_rounded,
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryMetric(
    String label,
    String value,
    Color color,
    IconData icon,
  ) {
    return Column(
      children: [
        Icon(icon, size: 20, color: color),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: Colors.grey),
        ),
      ],
    );
  }

  Widget _buildFilterChips(BuildContext context, bool isArabic) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          FilterChip(
            label: Text(isArabic ? 'الكل' : 'All'),
            selected: _selectedFilter == null,
            onSelected: (_) => setState(() => _selectedFilter = null),
          ),
          const SizedBox(width: 8),
          ...PurchaseRequestStatus.values.map((status) {
            final isSelected = _selectedFilter == status;
            return Padding(
              padding: const EdgeInsets.only(right: 8.0),
              child: FilterChip(
                label: Text(status.localized(isArabic)),
                selected: isSelected,
                onSelected: (_) => setState(() => _selectedFilter = status),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildPrCard(
    BuildContext context,
    PurchaseRequest pr,
    PurchasingProvider provider,
    bool canReceive,
    bool isArabic,
    bool isDark,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: SanaaCard(
        title: '${pr.prNumber} • ${pr.supplierName ?? (isArabic ? 'مورد محلي' : 'Local Supplier')}',
        subtitle: isArabic
            ? 'تاريخ الإنشاء: ${pr.createdAt.toString().substring(0, 10)} بواسطة ${pr.createdBy}'
            : 'Created: ${pr.createdAt.toString().substring(0, 10)} by ${pr.createdBy}',
        trailing: StatusChip(
          label: pr.status.localized(isArabic),
          color: _statusColor(pr.status),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Items Preview
            ...pr.items.map((item) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${item.quantityRequested} ${item.unit} - ${item.localizedName(isArabic)}',
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                      ),
                      Text(
                        item.totalCost.format(locale: isArabic ? 'ar' : 'en'),
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                )),
            const Divider(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  isArabic ? 'إجمالي الطلب:' : 'Total Amount:',
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
                Text(
                  pr.totalEstimatedCost.format(locale: isArabic ? 'ar' : 'en'),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
            if (pr.status == PurchaseRequestStatus.approved && canReceive) ...[
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: () => _showReceiveDialog(context, pr, provider, isArabic),
                icon: const Icon(Icons.inventory_rounded, size: 18),
                label: Text(
                  isArabic ? 'استلام البضاعة في المخزن' : 'Receive Goods into Stock',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.success,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Color _statusColor(PurchaseRequestStatus status) {
    switch (status) {
      case PurchaseRequestStatus.draft:
        return Colors.grey;
      case PurchaseRequestStatus.pendingApproval:
        return Colors.orange;
      case PurchaseRequestStatus.approved:
        return AppColors.primary;
      case PurchaseRequestStatus.rejected:
        return AppColors.error;
      case PurchaseRequestStatus.ordered:
        return Colors.indigo;
      case PurchaseRequestStatus.received:
        return AppColors.success;
    }
  }

  void _showReceiveDialog(
    BuildContext context,
    PurchaseRequest pr,
    PurchasingProvider provider,
    bool isArabic,
  ) {
    final firstItem = pr.items.isNotEmpty ? pr.items.first : null;
    final qtyCtrl = TextEditingController(
      text: firstItem != null ? firstItem.quantityRequested.toString() : '1.0',
    );

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(isArabic ? 'استلام بضاعة أمر الشراء' : 'Receive Purchase Goods'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isArabic
                  ? 'سيتم تسجيل حركة مخزنية واردة وتحديث متوسط تكلفة الخامة بالمعادلة المرجحة وحل تنبيهات العجز المرتبطة تلقائياً.'
                  : 'An inbound stock move will be recorded, weighted average cost updated, and shortage alerts resolved automatically.',
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: qtyCtrl,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: isArabic ? 'الكمية المستلمة فعلياً' : 'Actual Received Quantity',
                border: const OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(isArabic ? 'إلغاء' : 'Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              final messenger = ScaffoldMessenger.of(context);
              final qty = double.tryParse(qtyCtrl.text) ?? (firstItem?.quantityRequested ?? 1.0);
              Navigator.of(ctx).pop();
              final success = await provider.receiveGoods(
                prId: pr.id,
                receivedQuantity: qty,
                actorName: 'أمين المخزن (Demo)',
                actorRole: 'Warehouse Custodian',
              );
              if (mounted && success) {
                messenger.showSnackBar(
                  SnackBar(
                    content: Text(
                      isArabic
                          ? 'تم استلام البضاعة وتحديث أرصدة وتكاليف المخزن بنجاح'
                          : 'Goods received and inventory cost updated',
                    ),
                    backgroundColor: AppColors.success,
                  ),
                );
              }
            },
            style: FilledButton.styleFrom(backgroundColor: AppColors.success),
            child: Text(isArabic ? 'تأكيد الاستلام' : 'Confirm Receipt'),
          ),
        ],
      ),
    );
  }

  void _showCreatePrDialog(
    BuildContext context,
    PurchasingProvider provider,
    bool isArabic,
  ) {
    final materials = context.read<InventoryProvider>().materials;
    final suppliers = provider.suppliers;

    if (materials.isEmpty || suppliers.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(isArabic ? 'جارٍ تحميل البيانات، يرجى المحاولة بعد لحظات' : 'Loading data, try again'),
        ),
      );
      return;
    }

    RawMaterial selectedMat = materials.first;
    Supplier selectedSup = suppliers.first;
    final qtyCtrl = TextEditingController(text: '5.0');
    final costCtrl = TextEditingController(text: (selectedMat.averageCost.inEgp).toStringAsFixed(0));

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(isArabic ? 'إصدار طلب شراء خامات' : 'Create Purchase Request'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DropdownButtonFormField<Supplier>(
                  initialValue: selectedSup,
                  decoration: InputDecoration(
                    labelText: isArabic ? 'المورد' : 'Supplier',
                    border: const OutlineInputBorder(),
                  ),
                  items: suppliers
                      .map((s) => DropdownMenuItem(
                            value: s,
                            child: Text(s.nameAr.isNotEmpty ? s.nameAr : s.name),
                          ))
                      .toList(),
                  onChanged: (val) {
                    if (val != null) setDialogState(() => selectedSup = val);
                  },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<RawMaterial>(
                  initialValue: selectedMat,
                  decoration: InputDecoration(
                    labelText: isArabic ? 'الخامة المطلوبة' : 'Material',
                    border: const OutlineInputBorder(),
                  ),
                  items: materials
                      .map((m) => DropdownMenuItem(
                            value: m,
                            child: Text(m.nameAr),
                          ))
                      .toList(),
                  onChanged: (val) {
                    if (val != null) {
                      setDialogState(() {
                        selectedMat = val;
                        costCtrl.text = val.averageCost.inEgp.toStringAsFixed(0);
                      });
                    }
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: qtyCtrl,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: isArabic ? 'الكمية (${selectedMat.unit})' : 'Quantity (${selectedMat.unit})',
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: costCtrl,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: isArabic ? 'سعر الوحدة التقديري (ج.م)' : 'Estimated Unit Price (EGP)',
                    border: const OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(isArabic ? 'إلغاء' : 'Cancel'),
            ),
            FilledButton(
              onPressed: () async {
                final qty = double.tryParse(qtyCtrl.text) ?? 1.0;
                final unitPriceEgp = double.tryParse(costCtrl.text) ?? selectedMat.averageCost.inEgp;
                final unitCost = Money.fromEgp(unitPriceEgp);
                final totalCost = unitCost.multiplyByQuantity(qty);

                final prId = IdGenerator.nextUuid();
                final pr = PurchaseRequest(
                  id: prId,
                  prNumber: 'PR-${DateTime.now().millisecondsSinceEpoch % 100000}',
                  supplierId: selectedSup.id,
                  supplierName: selectedSup.nameAr.isNotEmpty ? selectedSup.nameAr : selectedSup.name,
                  status: PurchaseRequestStatus.pendingApproval,
                  items: [
                    PurchaseRequestItem(
                      id: IdGenerator.nextUuid(),
                      prId: prId,
                      materialId: selectedMat.id,
                      materialNameAr: selectedMat.nameAr,
                      materialNameEn: selectedMat.nameEn,
                      quantityRequested: qty,
                      quantityReceived: 0.0,
                      unit: selectedMat.unit,
                      estimatedUnitCost: unitCost,
                      totalCost: totalCost,
                    ),
                  ],
                  totalEstimatedCost: totalCost,
                  notes: 'طلب شراء يدوي من قسم المشتريات',
                  createdBy: 'مسؤول المشتريات (Demo)',
                  createdAt: DateTime.now(),
                  updatedAt: DateTime.now(),
                );

                final messenger = ScaffoldMessenger.of(context);
                Navigator.of(ctx).pop();
                final ok = await provider.createPurchaseRequest(pr);
                if (mounted && ok) {
                  messenger.showSnackBar(
                    SnackBar(
                      content: Text(
                        isArabic
                            ? 'تم إصدار طلب الشراء بنجاح وبانتظار الاعتماد'
                            : 'Purchase request created and pending approval',
                      ),
                      backgroundColor: AppColors.success,
                    ),
                  );
                }
              },
              style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
              child: Text(isArabic ? 'إصدار الطلب' : 'Create'),
            ),
          ],
        ),
      ),
    );
  }
}
