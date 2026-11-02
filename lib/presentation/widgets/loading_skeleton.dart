import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';

class LoadingSkeleton extends StatefulWidget {
  final double? width;
  final double height;
  final double borderRadius;
  final int? cardCount;

  const LoadingSkeleton({
    super.key,
    this.width,
    this.height = 20,
    this.borderRadius = AppDimensions.radiusSm,
    this.cardCount,
  });

  const LoadingSkeleton.line({
    super.key,
    this.width = double.infinity,
    this.height = 14,
    this.borderRadius = AppDimensions.radiusSm,
  }) : cardCount = null;

  const LoadingSkeleton.circle({
    super.key,
    double size = 48,
  })  : width = size,
        height = size,
        borderRadius = size / 2,
        cardCount = null;

  const LoadingSkeleton.card({
    super.key,
    this.width = double.infinity,
    this.height = 110,
    this.borderRadius = AppDimensions.radiusMd,
  }) : cardCount = null;

  static Widget list({int count = 4, double itemHeight = 90}) {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: count,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) => LoadingSkeleton.card(height: itemHeight),
    );
  }

  @override
  State<LoadingSkeleton> createState() => _LoadingSkeletonState();
}

class _LoadingSkeletonState extends State<LoadingSkeleton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat(reverse: true);
    _animation = Tween<double>(begin: 0.35, end: 0.75).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.cardCount != null) {
      return Column(
        children: List.generate(
          widget.cardCount!,
          (index) => const Padding(
            padding: EdgeInsets.only(bottom: 12.0),
            child: LoadingSkeleton.card(),
          ),
        ),
      );
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final baseColor = isDark ? AppColors.darkSurface : Colors.grey.shade200;

    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            color: baseColor.withValues(alpha: _animation.value),
            borderRadius: BorderRadius.circular(widget.borderRadius),
          ),
        );
      },
    );
  }
}
