import 'dart:async';

import 'package:crypto_explorer/features/coins/domain/entities/coin.dart';
import 'package:crypto_explorer/features/coins/domain/entities/price_point.dart';
import 'package:crypto_explorer/features/coins/domain/repositories/coin_repository.dart';
import 'package:crypto_explorer/features/coins/domain/usecases/get_coin_price_history.dart';
import 'package:crypto_explorer/features/coins/presentation/pages/coin_detail_page.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shimmer/shimmer.dart';

void main() {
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

  testWidgets('hides volume and 24-hour high and low on details', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: CoinDetailPage(
          coin: coin,
          getPriceHistory: GetCoinPriceHistory(_FakeRepository([])),
        ),
      ),
    );

    expect(find.text('24-hour volume'), findsNothing);
    expect(find.text('24-hour high'), findsNothing);
    expect(find.text('24-hour low'), findsNothing);
  });

  testWidgets('shows the 24-hour price chart when data is available', (
    tester,
  ) async {
    final history = [
      PricePoint(time: DateTime.utc(2025, 1, 1), price: 100),
      PricePoint(time: DateTime.utc(2025, 1, 1, 12), price: 110),
      PricePoint(time: DateTime.utc(2025, 1, 2), price: 105),
    ];

    await tester.pumpWidget(
      MaterialApp(
        home: CoinDetailPage(
          coin: coin,
          getPriceHistory: GetCoinPriceHistory(_FakeRepository(history)),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Price chart'), findsOneWidget);
    expect(find.text('24H'), findsOneWidget);
    expect(find.byType(LineChart), findsOneWidget);
  });

  testWidgets('shows a shimmer chart while price history is loading', (
    tester,
  ) async {
    final history = Completer<List<PricePoint>>();
    await tester.pumpWidget(
      MaterialApp(
        home: CoinDetailPage(
          coin: coin,
          getPriceHistory: GetCoinPriceHistory(
            _PendingHistoryRepository(history),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.byType(Shimmer), findsNWidgets(2));
    expect(find.byType(LineChart), findsNothing);

    history.complete([
      PricePoint(time: DateTime.utc(2025, 1, 1), price: 100),
      PricePoint(time: DateTime.utc(2025, 1, 2), price: 105),
    ]);
    await tester.pumpAndSettle();

    expect(find.byType(Shimmer), findsNothing);
    expect(find.byType(LineChart), findsOneWidget);
  });

  testWidgets('reload button fetches the chart history again', (tester) async {
    final repository = _FakeRepository([
      PricePoint(time: DateTime.utc(2025, 1, 1), price: 100),
      PricePoint(time: DateTime.utc(2025, 1, 2), price: 105),
    ]);
    await tester.pumpWidget(
      MaterialApp(
        home: CoinDetailPage(
          coin: coin,
          getPriceHistory: GetCoinPriceHistory(repository),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(repository.historyRequestCount, 1);
    await tester.tap(find.byTooltip('Reload price chart'));
    await tester.pumpAndSettle();

    expect(repository.historyRequestCount, 2);
    expect(find.byType(LineChart), findsOneWidget);
  });
}

class _FakeRepository implements CoinRepository {
  _FakeRepository(this.history);

  final List<PricePoint> history;
  int historyRequestCount = 0;

  @override
  Future<List<Coin>> getTopCoins() async => [];

  @override
  Future<List<PricePoint>> getPriceHistory(String coinId) async {
    historyRequestCount++;
    return history;
  }
}

class _PendingHistoryRepository implements CoinRepository {
  _PendingHistoryRepository(this.history);

  final Completer<List<PricePoint>> history;

  @override
  Future<List<Coin>> getTopCoins() async => [];

  @override
  Future<List<PricePoint>> getPriceHistory(String coinId) => history.future;
}
