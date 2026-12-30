import 'dart:async';

import 'package:crypto_explorer/features/coins/domain/entities/coin.dart';
import 'package:crypto_explorer/features/coins/domain/entities/price_point.dart';
import 'package:crypto_explorer/features/coins/domain/repositories/coin_repository.dart';
import 'package:crypto_explorer/features/coins/domain/usecases/get_coin_price_history.dart';
import 'package:crypto_explorer/features/coins/domain/usecases/get_top_coins.dart';
import 'package:crypto_explorer/features/coins/presentation/cubit/coins_cubit.dart';
import 'package:crypto_explorer/features/coins/presentation/cubit/coins_state.dart';
import 'package:crypto_explorer/features/coins/presentation/pages/coin_list_page.dart';
import 'package:crypto_explorer/features/coins/presentation/widgets/coin_list_skeleton.dart';
import 'package:crypto_explorer/features/coins/presentation/widgets/coin_list_tile.dart';
import 'package:crypto_explorer/features/coins/presentation/widgets/coin_shimmer_tile.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shimmer/shimmer.dart';

void main() {
  testWidgets('shows and clears coin skeletons as loading states change', (
    tester,
  ) async {
    const bitcoin = Coin(
      id: 'bitcoin',
      name: 'Bitcoin',
      symbol: 'btc',
      imageUrl: '',
      currentPrice: 65000,
      priceChangePercentage24h: 1.2,
      marketCapRank: 1,
      marketCap: 1200000,
      totalVolume: null,
      high24h: null,
      low24h: null,
      sparklinePrices: [64000, 65000, 66000],
    );
    final repository = _PendingRepository();
    final cubit = CoinsCubit(GetTopCoins(repository));
    final load = cubit.loadCoins();

    await tester.pumpWidget(
      BlocProvider.value(
        value: cubit,
        child: MaterialApp(
          home: CoinListPage(
            getPriceHistory: GetCoinPriceHistory(repository),
            isDarkMode: false,
            onToggleTheme: () {},
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.byType(Shimmer), findsNWidgets(2));
    expectSkeletonTileCount(tester, 7);
    expect(find.byType(CoinListTile), findsNothing);
    expect(find.text('Bitcoin'), findsNothing);

    repository.complete([bitcoin]);
    await load;
    await tester.pumpAndSettle();
    expect(find.byType(CoinShimmerTile), findsNothing);

    final refresh = cubit.loadCoins();
    expect(cubit.state, isA<CoinsLoading>());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(Shimmer), findsNWidgets(2));
    expectSkeletonTileCount(tester, 7);
    expect(find.byType(CoinListTile), findsNothing);

    repository.complete([bitcoin]);
    await refresh;
    await tester.pumpAndSettle();

    final failedRefresh = cubit.loadCoins();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expectSkeletonTileCount(tester, 7);
    repository.fail(Exception('offline'));
    await failedRefresh;
    await tester.pumpAndSettle();
    expect(find.byType(Shimmer), findsNothing);
    expect(find.byType(CoinShimmerTile), findsNothing);
    expect(find.text('Bitcoin'), findsOneWidget);
    expect(find.textContaining('Unable to load coin data.'), findsOneWidget);

    final emptyLoad = cubit.loadCoins();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expectSkeletonTileCount(tester, 7);
    repository.complete([]);
    await emptyLoad;
    await tester.pumpAndSettle();
    expect(find.text('No cryptocurrencies were found.'), findsOneWidget);
    expect(find.byType(CoinShimmerTile), findsNothing);

    final failedLoad = cubit.loadCoins();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expectSkeletonTileCount(tester, 7);
    repository.fail(Exception('offline'));
    await failedLoad;
    await tester.pumpAndSettle();
    expect(find.byType(Shimmer), findsNothing);
    expect(find.textContaining('Unable to load coin data.'), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
    await cubit.close();
  });

  testWidgets('search filters coins by name and symbol', (tester) async {
    const bitcoin = Coin(
      id: 'bitcoin',
      name: 'Bitcoin',
      symbol: 'btc',
      imageUrl: '',
      currentPrice: 65000,
      priceChangePercentage24h: 1.2,
      marketCapRank: 1,
      marketCap: 1200000,
      totalVolume: null,
      high24h: null,
      low24h: null,
      sparklinePrices: [64000, 65000, 66000],
    );
    const ethereum = Coin(
      id: 'ethereum',
      name: 'Ethereum',
      symbol: 'eth',
      imageUrl: '',
      currentPrice: 70000,
      priceChangePercentage24h: 0.5,
      marketCapRank: 2,
      marketCap: 1000000,
      totalVolume: null,
      high24h: null,
      low24h: null,
      sparklinePrices: [68000, 69000, 70000],
    );
    final repository = _FakeRepository([bitcoin, ethereum]);
    final cubit = CoinsCubit(GetTopCoins(repository));
    await cubit.loadCoins();

    await tester.pumpWidget(
      BlocProvider.value(
        value: cubit,
        child: MaterialApp(
          home: CoinListPage(
            getPriceHistory: GetCoinPriceHistory(repository),
            isDarkMode: false,
            onToggleTheme: () {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(Card), findsNWidgets(2));
    expect(find.byType(LineChart), findsNWidgets(2));
    expect(
      tester.widget<Card>(find.byType(Card).first).elevation,
      greaterThan(0),
    );
    expect(
      tester.getTopLeft(find.text('Bitcoin')).dy,
      lessThan(tester.getTopLeft(find.text('Ethereum')).dy),
    );

    await tester.tap(find.byTooltip('Refresh coins'));
    await tester.pumpAndSettle();
    expect(repository.requestCount, 2);

    await tester.tap(find.byTooltip('Sort coins'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Price (high to low)'));
    await tester.pumpAndSettle();

    expect(
      tester.getTopLeft(find.text('Ethereum')).dy,
      lessThan(tester.getTopLeft(find.text('Bitcoin')).dy),
    );

    await tester.enterText(find.byType(TextField), 'eth');
    await tester.pumpAndSettle();

    expect(find.text('Ethereum'), findsOneWidget);
    expect(find.text('Bitcoin'), findsNothing);
    await cubit.close();
  });
}

class _FakeRepository implements CoinRepository {
  _FakeRepository(this.coins);

  final List<Coin> coins;
  int requestCount = 0;

  @override
  Future<List<Coin>> getTopCoins() async {
    requestCount++;
    return coins;
  }

  @override
  Future<List<PricePoint>> getPriceHistory(String coinId) async => [];
}

class _PendingRepository implements CoinRepository {
  final _requests = <Completer<List<Coin>>>[];

  void complete(List<Coin> coins) => _requests.last.complete(coins);

  void fail(Object error) => _requests.last.completeError(error);

  @override
  Future<List<Coin>> getTopCoins() {
    final request = Completer<List<Coin>>();
    _requests.add(request);
    return request.future;
  }

  @override
  Future<List<PricePoint>> getPriceHistory(String coinId) async => [];
}

void expectSkeletonTileCount(WidgetTester tester, int expectedCount) {
  final listFinder = find.descendant(
    of: find.byType(CoinListSkeleton),
    matching: find.byType(ListView),
  );
  final delegate =
      tester.widget<ListView>(listFinder).childrenDelegate
          as SliverChildBuilderDelegate;
  expect(delegate.childCount, expectedCount);
}
