import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/localization/locale_provider.dart';
import '../../../domain/entities/approval.dart';
import '../../../domain/entities/purchase_request.dart';
import '../../providers/purchasing_provider.dart';
import '../../providers/user_role_provider.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/error_state_widget.dart';
import '../../widgets/loading_skeleton.dart';
import '../../widgets/sanaa_card.dart';
import '../../widgets/status_chip.dart';

class TasksApprovalsScreen extends StatefulWidget {
  const TasksApprovalsScreen({super.key});

  @override
  State<TasksApprovalsScreen> createState() => _TasksApprovalsScreenState();
}

class _TasksApprovalsScreenState extends State<TasksApprovalsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PurchasingProvider>().loadPurchasingData();
    });
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = context.watch<LocaleProvider>().isArabic;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final provider = context.watch<PurchasingProvider>();
    final userRole = context.watch<UserRoleProvider>().currentRole;
    final canApprove = userRole.canApproveBoms || userRole.canApprovePurchases;

    final pendingPrs = provider.pendingApprovalRequests;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isArabic ? 'المهام والاعتمادات الإدارية' : 'Tasks & Approvals',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () => provider.loadPurchasingData(),
          ),
        ],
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

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Role Permission Notice
                if (!canApprove)
                  Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.orange.withAlpha(25),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.orange),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.info_outline_rounded, color: Colors.orange),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            isArabic
                                ? 'أنت مسجل بصلاحية "${userRole.localizedName(isArabic)}". اعتماد أو رفض الطلبات مخصص لمدير المصنع أو صاحب العمل.'
                                : 'Logged in as "${userRole.localizedName(isArabic)}". Approval requires Manager or Owner role.',
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                  ),

                // Section 1: Pending Purchase Requests
                SanaaCard(
                  title: isArabic
                      ? 'طلبات الشراء المعلقة (${pendingPrs.length})'
                      : 'Pending Purchase Requests (${pendingPrs.length})',
                  subtitle: isArabic
                      ? 'طلبيات الخامات التي بانتظار موافقة الإدارة للتعميد والتوريد'
                      : 'Requisitions awaiting manager sign-off',
                  child: pendingPrs.isEmpty
                      ? EmptyStateWidget(
                          icon: Icons.done_all_rounded,
                          title: isArabic
                              ? 'لا توجد طلبات شراء معلقة'
                              : 'No Pending Requests',
                          message: isArabic
                              ? 'جميع طلبات الشراء تم مراجعتها واعتمادها'
                              : 'All purchase requisitions have been processed',
                        )
                      : Column(
                          children: pendingPrs
                              .map((pr) => _buildPendingPrCard(
                                    context,
                                    pr,
                                    provider,
                                    canApprove,
                                    isArabic,
                                    isDark,
                                  ))
                              .toList(),
                        ),
                ),
                const SizedBox(height: 20),

                // Section 2: Recent Approvals & Sign-offs
                _buildRecentApprovalsSection(context, provider, isArabic, isDark),
                const SizedBox(height: 32),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildPendingPrCard(
    BuildContext context,
    PurchaseRequest pr,
    PurchasingProvider provider,
    bool canApprove,
    bool isArabic,
    bool isDark,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey.shade900 : Colors.grey.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.withAlpha(50)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                pr.prNumber,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
              ),
              StatusChip(
                label: pr.status.localized(isArabic),
                color: Colors.orange,
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            isArabic
                ? 'المورد: ${pr.supplierName ?? "محلي"} • مُقدم الطلب: ${pr.createdBy}'
                : 'Supplier: ${pr.supplierName ?? "Local"} • By: ${pr.createdBy}',
            style: const TextStyle(fontSize: 12, color: Colors.grey),
          ),
          const SizedBox(height: 8),
          ...pr.items.map((item) => Text(
                '• ${item.quantityRequested} ${item.unit} - ${item.localizedName(isArabic)} (${item.totalCost.format(locale: isArabic ? 'ar' : 'en')})',
                style: const TextStyle(fontSize: 12),
              )),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                isArabic ? 'إجمالي التكلفة:' : 'Total Cost:',
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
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
          const Divider(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              OutlinedButton.icon(
                onPressed: canApprove
                    ? () => _handleDecision(context, pr, provider, ApprovalDecision.rejected, isArabic)
                    : null,
                icon: const Icon(Icons.close_rounded, size: 16, color: AppColors.error),
                label: Text(
                  isArabic ? 'رفض' : 'Reject',
                  style: const TextStyle(color: AppColors.error),
                ),
              ),
              const SizedBox(width: 8),
              FilledButton.icon(
                onPressed: canApprove
                    ? () => _handleDecision(context, pr, provider, ApprovalDecision.approved, isArabic)
                    : null,
                icon: const Icon(Icons.check_rounded, size: 16),
                label: Text(isArabic ? 'اعتماد الطلب' : 'Approve'),
                style: FilledButton.styleFrom(backgroundColor: AppColors.success),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRecentApprovalsSection(
    BuildContext context,
    PurchasingProvider provider,
    bool isArabic,
    bool isDark,
  ) {
    final processedPrs = provider.purchaseRequests
        .where((pr) => pr.status == PurchaseRequestStatus.approved || pr.status == PurchaseRequestStatus.rejected)
        .toList();

    return SanaaCard(
      title: isArabic ? 'سجل القرارات الأخيرة' : 'Recent Decisions History',
      child: processedPrs.isEmpty
          ? Text(
              isArabic ? 'لا توجد قرارات مسجلة حديثاً' : 'No recent decisions recorded',
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            )
          : Column(
              children: processedPrs.map((pr) {
                final isApproved = pr.status == PurchaseRequestStatus.approved;
                return ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    isApproved ? Icons.check_circle_rounded : Icons.cancel_rounded,
                    color: isApproved ? AppColors.success : AppColors.error,
                  ),
                  title: Text('${pr.prNumber} • ${pr.supplierName ?? ""}'),
                  subtitle: Text(
                    isArabic
                        ? 'القرار: ${pr.status.localized(isArabic)} • ${pr.updatedAt.toString().substring(0, 10)}'
                        : 'Status: ${pr.status.localized(isArabic)} • ${pr.updatedAt.toString().substring(0, 10)}',
                  ),
                  trailing: Text(
                    pr.totalEstimatedCost.format(locale: isArabic ? 'ar' : 'en'),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                );
              }).toList(),
            ),
    );
  }

  void _handleDecision(
    BuildContext context,
    PurchaseRequest pr,
    PurchasingProvider provider,
    ApprovalDecision decision,
    bool isArabic,
  ) {
    final noteCtrl = TextEditingController();
    final isApprove = decision == ApprovalDecision.approved;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          isApprove
              ? (isArabic ? 'تأكيد اعتماد طلب الشراء' : 'Confirm Purchase Approval')
              : (isArabic ? 'رفض طلب الشراء' : 'Reject Purchase Request'),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isApprove
                  ? (isArabic
                      ? 'هل تريد اعتماد أمر الشراء ${pr.prNumber} وإرساله للمورد؟'
                      : 'Approve PR ${pr.prNumber} for procurement?')
                  : (isArabic
                      ? 'هل أنت متأكد من رفض طلب الشراء؟'
                      : 'Reject PR ${pr.prNumber}?'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: noteCtrl,
              decoration: InputDecoration(
                labelText: isArabic ? 'ملاحظة الاعتماد (اختياري)' : 'Approval Note',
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
              Navigator.of(ctx).pop();
              if (isApprove) {
                await provider.approveRequest(
                  prId: pr.id,
                  approverName: 'الحاج مجدي',
                  approverRole: 'Factory Manager',
                  note: noteCtrl.text.isNotEmpty ? noteCtrl.text : null,
                );
              } else {
                await provider.rejectRequest(
                  prId: pr.id,
                  rejecterName: 'الحاج مجدي',
                  rejecterRole: 'Factory Manager',
                  note: noteCtrl.text.isNotEmpty ? noteCtrl.text : null,
                );
              }

              if (mounted) {
                messenger.showSnackBar(
                  SnackBar(
                    content: Text(
                      isApprove
                          ? (isArabic ? 'تم اعتماد طلب الشراء بنجاح' : 'PR approved successfully')
                          : (isArabic ? 'تم رفض طلب الشراء' : 'PR rejected'),
                    ),
                    backgroundColor: isApprove ? AppColors.success : AppColors.error,
                  ),
                );
              }
            },
            style: FilledButton.styleFrom(
              backgroundColor: isApprove ? AppColors.success : AppColors.error,
            ),
            child: Text(isApprove ? (isArabic ? 'اعتماد' : 'Approve') : (isArabic ? 'رفض' : 'Reject')),
          ),
        ],
      ),
    );
  }
}
