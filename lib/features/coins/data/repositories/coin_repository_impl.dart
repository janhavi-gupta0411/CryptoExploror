import '../../domain/entities/coin.dart';
import '../../domain/entities/price_point.dart';
import '../../domain/repositories/coin_repository.dart';
import '../datasources/coingecko_remote_data_source.dart';

class CoinRepositoryImpl implements CoinRepository {
  const CoinRepositoryImpl({required CoinGeckoRemoteDataSource dataSource})
    : _dataSource = dataSource;

  final CoinGeckoRemoteDataSource _dataSource;

  @override
  Future<List<Coin>> getTopCoins() async {
    final models = await _dataSource.fetchTopCoins();
    return models.map((model) => model.toEntity()).toList(growable: false);
  }

  @override
  Future<List<PricePoint>> getPriceHistory(String coinId) async {
    final models = await _dataSource.fetchPriceHistory(coinId);
    return models.map((model) => model.toEntity()).toList(growable: false);
  }
}
