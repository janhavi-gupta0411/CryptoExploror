import 'package:flutter/material.dart';

import 'coin_shimmer_tile.dart';
import 'shimmer_placeholder.dart';

class CoinListSkeleton extends StatelessWidget {
  const CoinListSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return ShimmerLoading(
      child: ListView.builder(
        physics: const NeverScrollableScrollPhysics(),
        itemCount: 7,
        itemBuilder: (context, index) => const CoinShimmerTile(),
      ),
    );
  }
}
