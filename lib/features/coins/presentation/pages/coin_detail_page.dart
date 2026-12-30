import 'package:flutter/material.dart';

import '../../domain/entities/coin.dart';
import '../../domain/usecases/get_coin_price_history.dart';
import '../widgets/price_chart.dart';
import '../widgets/shimmer_placeholder.dart';

class CoinDetailPage extends StatelessWidget {
  const CoinDetailPage({
    required this.coin,
    required this.getPriceHistory,
    super.key,
  });

  final Coin coin;
  final GetCoinPriceHistory getPriceHistory;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(coin.name)),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          if (coin.imageUrl.isNotEmpty)
            Center(
              child: Image.network(
                coin.imageUrl,
                width: 88,
                height: 88,
                loadingBuilder: (context, child, progress) => progress == null
                    ? child
                    : const ShimmerLoading(
                        child: ShimmerPlaceholder(
                          width: 88,
                          height: 88,
                          isCircle: true,
                        ),
                      ),
                errorBuilder: (_, __, ___) =>
                    const Icon(Icons.currency_bitcoin, size: 72),
              ),
            ),
          const SizedBox(height: 16),
          Text(
            '${coin.name} (${coin.symbol.toUpperCase()})',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(
            _formatPrice(coin.currentPrice),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 24),
          PriceChart(coinId: coin.id, getPriceHistory: getPriceHistory),
          const SizedBox(height: 16),
          _DetailRow(
            label: '24-hour change',
            value: _formatPercentage(coin.priceChangePercentage24h),
          ),
          _DetailRow(
            label: 'Market cap rank',
            value: coin.marketCapRank == null ? '—' : '#${coin.marketCapRank}',
          ),
          _DetailRow(label: 'Market cap', value: _formatPrice(coin.marketCap)),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(label),
      trailing: Text(value),
    );
  }
}

String _formatPrice(double? value) {
  if (value == null) return '—';
  final decimals = value.abs() < 1 ? 4 : 2;
  return '\$${value.toStringAsFixed(decimals)}';
}

String _formatPercentage(double? value) =>
    value == null ? '—' : '${value.toStringAsFixed(2)}%';
