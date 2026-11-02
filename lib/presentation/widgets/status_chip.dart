import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';
import '../../domain/entities/manufacturing_order.dart';
import '../../domain/entities/quality_check.dart';
import '../../domain/entities/sales_order.dart';
import '../../domain/entities/work_order.dart';

class StatusChip extends StatelessWidget {
  final String label;
  final Color color;
  final Color? backgroundColor;
  final IconData? icon;
  final VoidCallback? onTap;

  const StatusChip({
    super.key,
    required this.label,
    required this.color,
    this.backgroundColor,
    this.icon,
    this.onTap,
  });

  factory StatusChip.order(OrderStatus status, {required bool isArabic}) {
    Color color;
    switch (status) {
      case OrderStatus.inProduction:
        color = AppColors.statusInProgress;
        break;
      case OrderStatus.readyForDelivery:
        color = AppColors.statusPending;
        break;
      case OrderStatus.delivered:
        color = AppColors.statusCompleted;
        break;
      case OrderStatus.confirmed:
        color = AppColors.woodPrimary;
        break;
      case OrderStatus.draft:
      case OrderStatus.cancelled:
        color = AppColors.statusCancelled;
        break;
    }
    return StatusChip(label: status.localized(isArabic), color: color);
  }

  factory StatusChip.mo(MoStatus status, {required bool isArabic}) {
    Color color;
    switch (status) {
      case MoStatus.inProgress:
        color = AppColors.statusInProgress;
        break;
      case MoStatus.qualityInspection:
        color = AppColors.statusPending;
        break;
      case MoStatus.completed:
        color = AppColors.statusCompleted;
        break;
      case MoStatus.delayed:
        color = AppColors.statusRework;
        break;
      case MoStatus.scheduled:
        color = AppColors.woodPrimary;
        break;
    }
    return StatusChip(label: status.localized(isArabic), color: color);
  }

  factory StatusChip.qc(QcResult result, {required bool isArabic}) {
    Color color;
    IconData icon;
    switch (result) {
      case QcResult.passed:
        color = AppColors.statusCompleted;
        icon = Icons.check_circle_outline;
        break;
      case QcResult.rework:
        color = AppColors.statusRework;
        icon = Icons.replay_outlined;
        break;
      case QcResult.rejected:
        color = Colors.red;
        icon = Icons.cancel_outlined;
        break;
    }
    return StatusChip(
      label: result.localized(isArabic),
      color: color,
      icon: icon,
    );
  }

  factory StatusChip.workOrder(WorkOrderStatus status, {required bool isArabic}) {
    Color color;
    switch (status) {
      case WorkOrderStatus.inProgress:
        color = AppColors.statusInProgress;
        break;
      case WorkOrderStatus.completed:
        color = AppColors.statusCompleted;
        break;
      case WorkOrderStatus.reworkRequired:
        color = AppColors.statusRework;
        break;
      case WorkOrderStatus.pending:
        color = AppColors.statusCancelled;
        break;
    }
    return StatusChip(label: status.localized(isArabic), color: color);
  }

  @override
  Widget build(BuildContext context) {
    final bg = backgroundColor ?? color.withAlpha(28);

    Widget chip = Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
        border: Border.all(color: color.withAlpha(70), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: color),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );

    if (onTap != null) {
      chip = InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
        child: chip,
      );
    }

    return chip;
  }
}
