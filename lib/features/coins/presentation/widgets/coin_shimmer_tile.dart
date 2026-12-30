import 'package:flutter/material.dart';

import 'shimmer_placeholder.dart';

class CoinShimmerTile extends StatelessWidget {
  const CoinShimmerTile({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Card(
      elevation: 3,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: CircleAvatar(
          radius: 28,
          backgroundColor: colors.surfaceContainerHighest,
          child: const ShimmerPlaceholder(
            width: 52,
            height: 52,
            isCircle: true,
          ),
        ),
        title: const FractionallySizedBox(
          widthFactor: 0.78,
          alignment: Alignment.centerLeft,
          child: ShimmerPlaceholder(
            width: double.infinity,
            height: 14,
            borderRadius: 7,
          ),
        ),
        subtitle: const Padding(
          padding: EdgeInsets.only(top: 8),
          child: FractionallySizedBox(
            widthFactor: 0.58,
            alignment: Alignment.centerLeft,
            child: ShimmerPlaceholder(
              width: double.infinity,
              height: 10,
              borderRadius: 5,
            ),
          ),
        ),
        trailing: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ShimmerPlaceholder(width: 64, height: 36, borderRadius: 8),
            SizedBox(width: 12),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                ShimmerPlaceholder(width: 72, height: 14, borderRadius: 7),
                SizedBox(height: 4),
                ShimmerPlaceholder(width: 44, height: 12, borderRadius: 6),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
