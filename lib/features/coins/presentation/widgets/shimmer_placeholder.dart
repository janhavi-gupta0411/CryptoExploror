import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class ShimmerLoading extends StatelessWidget {
  const ShimmerLoading({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    final baseColor = isDarkMode
        ? colors.surfaceContainerHighest
        : Colors.grey.shade300;
    final highlightColor = isDarkMode
        ? colors.onSurfaceVariant
        : Colors.grey.shade100;

    return Shimmer(
      period: const Duration(milliseconds: 1500),
      direction: ShimmerDirection.ltr,
      gradient: LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [baseColor, baseColor, highlightColor, baseColor, baseColor],
        stops: const [0, 0.35, 0.5, 0.65, 1],
      ),
      child: child,
    );
  }
}

class ShimmerPlaceholder extends StatelessWidget {
  const ShimmerPlaceholder({
    required this.width,
    required this.height,
    this.borderRadius = 8,
    this.isCircle = false,
    super.key,
  });

  final double width;
  final double height;
  final double borderRadius;
  final bool isCircle;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.onSurface,
        shape: isCircle ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: isCircle ? null : BorderRadius.circular(borderRadius),
      ),
    );
  }
}
