import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';
import '../../domain/entities/sales_order.dart';

class StatusBadge extends StatelessWidget {
  final OrderStatus status;
  final bool isArabic;

  const StatusBadge({
    super.key,
    required this.status,
    required this.isArabic,
  });

  @override
  Widget build(BuildContext context) {
    Color bgColor;
    Color fgColor;

    switch (status) {
      case OrderStatus.inProduction:
        bgColor = AppColors.statusInProgress.withAlpha(30);
        fgColor = AppColors.statusInProgress;
        break;
      case OrderStatus.confirmed:
        bgColor = AppColors.statusPending.withAlpha(30);
        fgColor = AppColors.statusPending;
        break;
      case OrderStatus.readyForDelivery:
        bgColor = AppColors.statusCompleted.withAlpha(30);
        fgColor = AppColors.statusCompleted;
        break;
      case OrderStatus.delivered:
        bgColor = AppColors.statusDelivered.withAlpha(30);
        fgColor = AppColors.statusDelivered;
        break;
      case OrderStatus.draft:
      case OrderStatus.cancelled:
        bgColor = AppColors.statusCancelled.withAlpha(30);
        fgColor = AppColors.statusCancelled;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(AppDimensions.radiusXs),
      ),
      child: Text(
        status.localized(isArabic),
        style: TextStyle(
          color: fgColor,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
