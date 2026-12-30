import '../entities/coin.dart';
import '../entities/price_point.dart';

abstract interface class CoinRepository {
  Future<List<Coin>> getTopCoins();
  Future<List<PricePoint>> getPriceHistory(String coinId);
}
