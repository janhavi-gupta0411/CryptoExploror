import 'dart:async';

import 'package:crypto_explorer/main.dart' as app;
import 'package:crypto_explorer/features/coins/domain/entities/coin.dart';
import 'package:crypto_explorer/features/coins/domain/entities/price_point.dart';
import 'package:crypto_explorer/features/coins/domain/repositories/coin_repository.dart';
import 'package:crypto_explorer/features/coins/domain/usecases/get_coin_price_history.dart';
import 'package:crypto_explorer/features/coins/domain/usecases/get_top_coins.dart';
import 'package:crypto_explorer/features/coins/presentation/widgets/coin_list_skeleton.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows the full list skeleton during the app startup request', (
    tester,
  ) async {
    final repository = _PendingRepository();
    await tester.pumpWidget(
      app.CryptoExplorerApp(
        getTopCoins: GetTopCoins(repository),
        getPriceHistory: GetCoinPriceHistory(repository),
      ),
    );
    await tester.pump();

    expect(find.byType(CoinListSkeleton), findsOneWidget);
    final skeletonList = tester.widget<ListView>(
      find.descendant(
        of: find.byType(CoinListSkeleton),
        matching: find.byType(ListView),
      ),
    );
    expect(
      (skeletonList.childrenDelegate as SliverChildBuilderDelegate).childCount,
      7,
    );
    expect(find.text('Bitcoin'), findsNothing);

    repository.response.complete([]);
    await tester.pumpAndSettle();

    expect(find.byType(CoinListSkeleton), findsNothing);
    expect(find.text('No cryptocurrencies were found.'), findsOneWidget);
  });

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

class _PendingRepository implements CoinRepository {
  final response = Completer<List<Coin>>();

  @override
  Future<List<Coin>> getTopCoins() => response.future;

  @override
  Future<List<PricePoint>> getPriceHistory(String coinId) async => [];
}
