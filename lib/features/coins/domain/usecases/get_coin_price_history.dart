import '../entities/price_point.dart';
import '../repositories/coin_repository.dart';

class GetCoinPriceHistory {
  const GetCoinPriceHistory(this._repository);

  final CoinRepository _repository;

  Future<List<PricePoint>> call(String coinId) =>
      _repository.getPriceHistory(coinId);
}
