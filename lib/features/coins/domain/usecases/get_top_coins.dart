import '../entities/coin.dart';
import '../repositories/coin_repository.dart';

class GetTopCoins {
  const GetTopCoins(this._repository);

  final CoinRepository _repository;

  Future<List<Coin>> call() => _repository.getTopCoins();
}
