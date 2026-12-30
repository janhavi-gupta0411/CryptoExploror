import 'package:crypto_explorer/main.dart' as app;
import 'package:crypto_explorer/features/coins/domain/entities/coin.dart';
import 'package:crypto_explorer/features/coins/domain/entities/price_point.dart';
import 'package:crypto_explorer/features/coins/domain/repositories/coin_repository.dart';
import 'package:crypto_explorer/features/coins/domain/usecases/get_coin_price_history.dart';
import 'package:crypto_explorer/features/coins/domain/usecases/get_top_coins.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('theme button switches between light and dark modes', (
    tester,
  ) async {
    final repository = _EmptyRepository();
    await tester.pumpWidget(
      app.CryptoExplorerApp(
        getTopCoins: GetTopCoins(repository),
        getPriceHistory: GetCoinPriceHistory(repository),
      ),
    );
    await tester.pumpAndSettle();

    final scaffold = find.byType(Scaffold);
    expect(Theme.of(tester.element(scaffold)).brightness, Brightness.light);

    await tester.tap(find.byTooltip('Switch to dark theme'));
    await tester.pumpAndSettle();

    expect(Theme.of(tester.element(scaffold)).brightness, Brightness.dark);
    expect(find.byTooltip('Switch to light theme'), findsOneWidget);
  });
}

class _EmptyRepository implements CoinRepository {
  @override
  Future<List<Coin>> getTopCoins() async => [];

  @override
  Future<List<PricePoint>> getPriceHistory(String coinId) async => [];
}
