import 'package:crypto_explorer/features/coins/domain/entities/coin.dart';
import 'package:crypto_explorer/features/coins/presentation/pages/coin_detail_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('hides volume and 24-hour high and low on details', (
    tester,
  ) async {
    const coin = Coin(
      id: 'bitcoin',
      name: 'Bitcoin',
      symbol: 'btc',
      imageUrl: '',
      currentPrice: 65000,
      priceChangePercentage24h: 1.2,
      marketCapRank: 1,
      marketCap: 1200000,
      totalVolume: 500000,
      high24h: 66000,
      low24h: 64000,
    );

    await tester.pumpWidget(
      const MaterialApp(home: CoinDetailPage(coin: coin)),
    );

    expect(find.text('24-hour volume'), findsNothing);
    expect(find.text('24-hour high'), findsNothing);
    expect(find.text('24-hour low'), findsNothing);
  });
}
