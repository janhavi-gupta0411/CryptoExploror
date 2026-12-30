import 'package:crypto_explorer/features/coins/domain/entities/coin.dart';
import 'package:crypto_explorer/features/coins/domain/repositories/coin_repository.dart';
import 'package:crypto_explorer/features/coins/domain/usecases/get_top_coins.dart';
import 'package:crypto_explorer/features/coins/presentation/cubit/coins_cubit.dart';
import 'package:crypto_explorer/features/coins/presentation/pages/coin_list_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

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
      marketCap: null,
      totalVolume: null,
      high24h: null,
      low24h: null,
    );
    const ethereum = Coin(
      id: 'ethereum',
      name: 'Ethereum',
      symbol: 'eth',
      imageUrl: '',
      currentPrice: 3500,
      priceChangePercentage24h: 0.5,
      marketCapRank: 2,
      marketCap: null,
      totalVolume: null,
      high24h: null,
      low24h: null,
    );
    final cubit = CoinsCubit(GetTopCoins(_FakeRepository([bitcoin, ethereum])));
    await cubit.loadCoins();

    await tester.pumpWidget(
      BlocProvider.value(
        value: cubit,
        child: const MaterialApp(home: CoinListPage()),
      ),
    );
    await tester.pumpAndSettle();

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

  @override
  Future<List<Coin>> getTopCoins() async => coins;
}
