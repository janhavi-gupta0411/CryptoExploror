import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/coin.dart';
import '../../domain/usecases/get_top_coins.dart';
import 'coins_state.dart';

class CoinsCubit extends Cubit<CoinsState> {
  CoinsCubit(this._getTopCoins) : super(const CoinsInitial());

  final GetTopCoins _getTopCoins;
  int _loadGeneration = 0;

  Future<void> loadCoins() async {
    final generation = ++_loadGeneration;
    final previousCoins = switch (state) {
      CoinsSuccess(:final coins) => coins,
      CoinsLoading(:final previousCoins) => previousCoins,
      CoinsError(:final previousCoins) => previousCoins,
      _ => const <Coin>[],
    };
    emit(CoinsLoading(previousCoins: previousCoins));

    try {
      final coins = (await _getTopCoins()).take(20).toList(growable: false);
      if (generation != _loadGeneration) return;
      if (coins.isEmpty) {
        emit(const CoinsEmpty());
      } else {
        emit(CoinsSuccess(coins));
      }
    } catch (error, stackTrace) {
      if (generation != _loadGeneration) return;
      addError(error, stackTrace);
      emit(
        CoinsError(
          'Unable to load coin data. Check your connection and try again.',
          previousCoins: previousCoins,
        ),
      );
    }
  }
}
