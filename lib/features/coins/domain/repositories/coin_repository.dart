import '../entities/coin.dart';

abstract interface class CoinRepository {
  Future<List<Coin>> getTopCoins();
}
