import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/coin.dart';
import '../../domain/usecases/get_top_coins.dart';
import 'coins_state.dart';

class CoinsCubit extends Cubit<CoinsState> {
  CoinsCubit(this._getTopCoins) : super(const CoinsInitial());

  final GetTopCoins _getTopCoins;

  Future<void> loadCoins() async {
    final previousCoins = switch (state) {
      CoinsSuccess(:final coins) => coins,
      CoinsLoading(:final previousCoins) => previousCoins,
      CoinsError(:final previousCoins) => previousCoins,
      _ => const <Coin>[],
    };
    emit(CoinsLoading(previousCoins: previousCoins));

    try {
      final coins = await _getTopCoins();
      if (coins.isEmpty) {
        emit(const CoinsEmpty());
      } else {
        emit(CoinsSuccess(coins));
      }
    } catch (_) {
      emit(
        CoinsError(
          'Could not load cryptocurrencies. Please try again.',
          previousCoins: previousCoins,
        ),
      );
    }
  }
}
