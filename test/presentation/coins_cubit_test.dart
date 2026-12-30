import 'package:crypto_explorer/features/coins/domain/entities/coin.dart';
import 'package:crypto_explorer/features/coins/domain/repositories/coin_repository.dart';
import 'package:crypto_explorer/features/coins/domain/usecases/get_top_coins.dart';
import 'package:crypto_explorer/features/coins/presentation/cubit/coins_cubit.dart';
import 'package:crypto_explorer/features/coins/presentation/cubit/coins_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const coin = Coin(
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

  test('emits loading followed by success', () async {
    final cubit = CoinsCubit(GetTopCoins(_FakeRepository([coin])));
    final emissions = expectLater(
      cubit.stream,
      emitsInOrder([isA<CoinsLoading>(), isA<CoinsSuccess>()]),
    );

    await cubit.loadCoins();
    await emissions;
    expect((cubit.state as CoinsSuccess).coins.single.name, 'Bitcoin');
    await cubit.close();
  });

  test('emits the empty state when there are no coins', () async {
    final cubit = CoinsCubit(GetTopCoins(_FakeRepository([])));

    await cubit.loadCoins();

    expect(cubit.state, isA<CoinsEmpty>());
    await cubit.close();
  });

  test('emits a recoverable error when loading fails', () async {
    final cubit = CoinsCubit(GetTopCoins(_FailingRepository()));

    await cubit.loadCoins();

    expect(cubit.state, isA<CoinsError>());
    await cubit.close();
  });

  test('limits displayed coins to the top 20', () async {
    final coins = List.generate(
      25,
      (index) => Coin(
        id: 'coin-$index',
        name: 'Coin $index',
        symbol: 'c$index',
        imageUrl: '',
        currentPrice: null,
        priceChangePercentage24h: null,
        marketCapRank: index + 1,
        marketCap: null,
        totalVolume: null,
        high24h: null,
        low24h: null,
      ),
    );
    final cubit = CoinsCubit(GetTopCoins(_FakeRepository(coins)));

    await cubit.loadCoins();

    expect((cubit.state as CoinsSuccess).coins, hasLength(20));
    await cubit.close();
  });

}

class _FakeRepository implements CoinRepository {
  _FakeRepository(this.coins);

  final List<Coin> coins;

  @override
  Future<List<Coin>> getTopCoins() async => coins;
}

class _FailingRepository implements CoinRepository {
  @override
  Future<List<Coin>> getTopCoins() async => throw Exception('offline');
}
