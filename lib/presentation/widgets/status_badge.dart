import 'package:flutter/material.dart';
import '../../core/constants/app_dimensions.dart';
import '../../core/theme/furniflow_semantic_colors.dart';
import '../../domain/entities/sales_order.dart';

class StatusBadge extends StatelessWidget {
  final OrderStatus status;
  final bool isArabic;

  const StatusBadge({super.key, required this.status, required this.isArabic});

  @override
  Widget build(BuildContext context) {
    final semantic = FurniFlowSemanticColors.of(context);
    final (Color fgColor, Color bgColor) = switch (status) {
      OrderStatus.inProduction => (semantic.info, semantic.infoContainer),
      OrderStatus.confirmed => (semantic.warning, semantic.warningContainer),
      OrderStatus.readyForDelivery => (
        semantic.success,
        semantic.successContainer,
      ),
      OrderStatus.delivered => (
        semantic.delivered,
        semantic.deliveredContainer,
      ),
      OrderStatus.draft ||
      OrderStatus.cancelled => (semantic.neutral, semantic.neutralContainer),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(AppDimensions.radiusXs),
      ),
      child: Text(
        status.localized(isArabic),
        style: Theme.of(
          context,
        ).textTheme.labelMedium!.copyWith(color: fgColor),
      ),
    );
  }
}
