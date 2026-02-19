import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../theme/app_theme.dart';

/// Widget de skeleton loading com animação shimmer simples
class SkeletonBox extends StatefulWidget {
  final double width;
  final double height;
  final BorderRadius? borderRadius;

  const SkeletonBox({
    super.key,
    required this.width,
    required this.height,
    this.borderRadius,
  });

  @override
  State<SkeletonBox> createState() => _SkeletonBoxState();
}

class _SkeletonBoxState extends State<SkeletonBox> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [
                AppTheme.dividerColor,
                Colors.grey[200]!,
                AppTheme.dividerColor,
              ],
              stops: [
                math.max(0, _controller.value - 0.3),
                _controller.value,
                math.min(1, _controller.value + 0.3),
              ],
            ),
            borderRadius: widget.borderRadius ?? BorderRadius.circular(AppTheme.radiusM),
          ),
        );
      },
    );
  }
}

/// Skeleton para card de lista
class SkeletonListCard extends StatelessWidget {
  const SkeletonListCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spacingM),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(AppTheme.radiusL),
        boxShadow: AppTheme.softShadow,
      ),
      child: Row(
        children: [
          const SkeletonBox(width: 48, height: 48, borderRadius: BorderRadius.all(Radius.circular(12))),
          const SizedBox(width: AppTheme.spacingM),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SkeletonBox(width: double.infinity, height: 16, borderRadius: const BorderRadius.all(Radius.circular(4))),
                const SizedBox(height: 8),
                SkeletonBox(width: 100, height: 12, borderRadius: const BorderRadius.all(Radius.circular(4))),
              ],
            ),
          ),
          const SizedBox(width: AppTheme.spacingS),
          const SkeletonBox(width: 40, height: 40, borderRadius: BorderRadius.all(Radius.circular(20))),
        ],
      ),
    );
  }
}

/// Skeleton para card de oferta
class SkeletonDealCard extends StatelessWidget {
  const SkeletonDealCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 130,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(AppTheme.radiusM),
        boxShadow: AppTheme.softShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const SkeletonBox(width: 32, height: 32, borderRadius: BorderRadius.all(Radius.circular(8))),
              const SkeletonBox(width: 40, height: 18, borderRadius: BorderRadius.all(Radius.circular(12))),
            ],
          ),
          const SizedBox(height: 8),
          const SkeletonBox(width: double.infinity, height: 14, borderRadius: BorderRadius.all(Radius.circular(4))),
          const SizedBox(height: 4),
          const SkeletonBox(width: 60, height: 12, borderRadius: BorderRadius.all(Radius.circular(4))),
          const SizedBox(height: 8),
          const SkeletonBox(width: 80, height: 16, borderRadius: BorderRadius.all(Radius.circular(4))),
        ],
      ),
    );
  }
}
