import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/localization/locale_provider.dart';
import '../../../domain/entities/audit_log_entry.dart';
import '../../providers/purchasing_provider.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/error_state_widget.dart';
import '../../widgets/loading_skeleton.dart';
import '../../widgets/sanaa_card.dart';

class AuditLogScreen extends StatefulWidget {
  const AuditLogScreen({super.key});

  @override
  State<AuditLogScreen> createState() => _AuditLogScreenState();
}

class _AuditLogScreenState extends State<AuditLogScreen> {
  String? _selectedFilter;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PurchasingProvider>().loadAuditLogs();
    });
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = context.watch<LocaleProvider>().isArabic;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final provider = context.watch<PurchasingProvider>();

    final allLogs = provider.auditLogs;
    final filteredLogs = _selectedFilter == null
        ? allLogs
        : allLogs.where((l) => l.entityType == _selectedFilter).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isArabic ? 'سجل العمليات والرقابة (Audit Log)' : 'Audit & Activity Log',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () => provider.loadAuditLogs(),
          ),
        ],
      ),
      body: Builder(
        builder: (context) {
          if (provider.isLoading && allLogs.isEmpty) {
            return const LoadingSkeleton(cardCount: 4);
          }

          if (provider.errorMessage != null && allLogs.isEmpty) {
            return ErrorStateWidget(
              message: provider.errorMessage!,
              onRetry: () => provider.loadAuditLogs(),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Filter chips
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      FilterChip(
                        label: Text(isArabic ? 'الكل' : 'All'),
                        selected: _selectedFilter == null,
                        onSelected: (_) => setState(() => _selectedFilter = null),
                      ),
                      const SizedBox(width: 8),
                      FilterChip(
                        label: Text(isArabic ? 'المشتريات' : 'Purchasing'),
                        selected: _selectedFilter == 'purchase_request',
                        onSelected: (_) => setState(() => _selectedFilter = 'purchase_request'),
                      ),
                      const SizedBox(width: 8),
                      FilterChip(
                        label: Text(isArabic ? 'المقايسات والـ BOM' : 'BOM Costing'),
                        selected: _selectedFilter == 'order_bom',
                        onSelected: (_) => setState(() => _selectedFilter = 'order_bom'),
                      ),
                      const SizedBox(width: 8),
                      FilterChip(
                        label: Text(isArabic ? 'حجوزات المخزن' : 'Reservations'),
                        selected: _selectedFilter == 'sales_order',
                        onSelected: (_) => setState(() => _selectedFilter = 'sales_order'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                if (filteredLogs.isEmpty)
                  EmptyStateWidget(
                    icon: Icons.history_rounded,
                    title: isArabic ? 'لا توجد سجلات رقابية' : 'No Audit Entries',
                    message: isArabic
                        ? 'لم يتم تسجيل أي عمليات بعد'
                        : 'No activity has been recorded yet',
                  )
                else
                  ...filteredLogs.map((entry) => _buildAuditTile(entry, isArabic, isDark)),
                const SizedBox(height: 32),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildAuditTile(AuditLogEntry entry, bool isArabic, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10.0),
      child: SanaaCard(
        title: entry.actionDescription(isArabic),
        subtitle: '${entry.actorName} (${entry.actorRole}) • ${entry.timestamp.toString().substring(0, 16)}',
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: _actionColor(entry.action).withAlpha(25),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: _actionColor(entry.action).withAlpha(100)),
          ),
          child: Text(
            entry.entityType,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: _actionColor(entry.action),
            ),
          ),
        ),
        child: Text(
          entry.details,
          style: const TextStyle(fontSize: 13),
        ),
      ),
    );
  }

  Color _actionColor(String action) {
    if (action.contains('approved') || action.contains('received')) {
      return AppColors.success;
    } else if (action.contains('rejected')) {
      return AppColors.error;
    } else if (action.contains('reserved')) {
      return AppColors.primary;
    }
    return Colors.indigo;
  }
}
