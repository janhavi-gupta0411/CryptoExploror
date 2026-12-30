import '../../domain/entities/coin.dart';

sealed class CoinsState {
  const CoinsState();
}

final class CoinsInitial extends CoinsState {
  const CoinsInitial();
}

final class CoinsLoading extends CoinsState {
  const CoinsLoading({this.previousCoins = const []});

  final List<Coin> previousCoins;
}

final class CoinsSuccess extends CoinsState {
  const CoinsSuccess(this.coins);

  final List<Coin> coins;
}

final class CoinsEmpty extends CoinsState {
  const CoinsEmpty();
}

final class CoinsError extends CoinsState {
  const CoinsError(this.message, {this.previousCoins = const []});

  final String message;
  final List<Coin> previousCoins;
}
