import 'package:crypto_explorer/features/coins/domain/entities/coin.dart';
import 'package:crypto_explorer/features/coins/domain/entities/price_point.dart';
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

  test('keeps cached coins when a refresh fails', () async {
    final cubit = CoinsCubit(GetTopCoins(_FailAfterFirstRepository(coin)));

    await cubit.loadCoins();
    await cubit.loadCoins();

    final state = cubit.state as CoinsError;
    expect(state.previousCoins, [coin]);
    await cubit.close();
  });
}

class _FakeRepository implements CoinRepository {
  _FakeRepository(this.coins);

  final List<Coin> coins;

  @override
  Future<List<Coin>> getTopCoins() async => coins;

  @override
  Future<List<PricePoint>> getPriceHistory(String coinId) async => [];
}

class _FailingRepository implements CoinRepository {
  @override
  Future<List<Coin>> getTopCoins() async => throw Exception('offline');

  @override
  Future<List<PricePoint>> getPriceHistory(String coinId) async => [];
}

class _FailAfterFirstRepository implements CoinRepository {
  _FailAfterFirstRepository(this.coin);

  final Coin coin;
  int _requests = 0;

  @override
  Future<List<Coin>> getTopCoins() async {
    if (_requests++ == 0) return [coin];
    throw Exception('offline');
  }

  @override
  Future<List<PricePoint>> getPriceHistory(String coinId) async => [];
}
