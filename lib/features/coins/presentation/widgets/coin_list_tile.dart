import 'package:flutter/material.dart';

import '../../domain/entities/coin.dart';
import 'coin_sparkline.dart';

class CoinListTile extends StatelessWidget {
  const CoinListTile({
    required this.coin,
    required this.rank,
    required this.onTap,
    super.key,
  });

  final Coin coin;
  final int rank;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final change = coin.priceChangePercentage24h;
    final changeColor = change == null
        ? Theme.of(context).colorScheme.onSurfaceVariant
        : change >= 0
            ? Colors.green.shade700
            : Colors.red.shade700;

    return Card(
      elevation: 3,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        onTap: onTap,
        leading: CircleAvatar(
          radius: 28,
          backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
          child: ClipOval(
                child: coin.imageUrl.isEmpty
                    ? const Icon(Icons.currency_bitcoin, size: 32)
                    : Image.network(
                        coin.imageUrl,
                        width: 52,
                        height: 52,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) =>
                            const Icon(Icons.currency_bitcoin, size: 32),
                      ),
          ),
        ),
        title: Text(
          coin.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text('${coin.symbol.toUpperCase()} · Rank #$rank'),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
                CoinSparkline(coin: coin),
                const SizedBox(width: 12),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(_formatPrice(coin.currentPrice)),
                    const SizedBox(height: 4),
                    Text(
                      change == null ? '—' : '${change.toStringAsFixed(2)}%',
                      style: TextStyle(color: changeColor),
                    ),
                  ],
                ),
          ],
        ),
      ),
    );
  }
}

String _formatPrice(double? price) {
  if (price == null) return '—';
  final decimals = price.abs() < 1 ? 4 : 2;
  return '\$${price.toStringAsFixed(decimals)}';
}
