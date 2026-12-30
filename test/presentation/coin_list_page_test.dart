import 'package:crypto_explorer/features/coins/domain/entities/coin.dart';
import 'package:crypto_explorer/features/coins/domain/entities/price_point.dart';
import 'package:crypto_explorer/features/coins/domain/repositories/coin_repository.dart';
import 'package:crypto_explorer/features/coins/domain/usecases/get_coin_price_history.dart';
import 'package:crypto_explorer/features/coins/domain/usecases/get_top_coins.dart';
import 'package:crypto_explorer/features/coins/presentation/cubit/coins_cubit.dart';
import 'package:crypto_explorer/features/coins/presentation/pages/coin_list_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fl_chart/fl_chart.dart';

void main() {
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
