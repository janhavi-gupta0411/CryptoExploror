import 'dart:convert';

import 'package:crypto_explorer/features/coins/data/datasources/coingecko_remote_data_source.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test(
    'requests the top 20 market-ranked coins and parses market data',
    () async {
      final client = MockClient((request) async {
        expect(request.url.host, 'api.coingecko.com');
        expect(request.url.path, '/api/v3/coins/markets');
        expect(request.url.queryParameters['per_page'], '20');
        expect(request.url.queryParameters['page'], '1');
        expect(request.url.queryParameters['order'], 'market_cap_desc');
        expect(request.url.queryParameters['price_change_percentage'], '24h');
        expect(request.url.queryParameters['sparkline'], 'true');
        return http.Response(
          jsonEncode([
            {
              'id': 'bitcoin',
              'name': 'Bitcoin',
              'symbol': 'btc',
              'image': 'https://example.com/bitcoin.png',
              'current_price': 65000.25,
              'price_change_percentage_24h': 2.5,
              'market_cap_rank': 1,
              'market_cap': 1200000,
              'total_volume': 500000,
              'high_24h': 66000,
              'low_24h': 64000,
              'sparkline_in_7d': {
                'price': [64000, 65000, 65500],
              },
            },
          ]),
          200,
        );
      });

      final coins = await CoinGeckoRemoteDataSource(client: client)
          .fetchTopCoins();

      expect(coins, hasLength(1));
      expect(coins.single.name, 'Bitcoin');
      expect(coins.single.currentPrice, 65000.25);
      expect(coins.single.priceChangePercentage24h, 2.5);
      expect(coins.single.sparklinePrices, [64000, 65000, 65500]);
    },
  );

  test('throws when CoinGecko responds with a non-success status', () async {
    final client = MockClient((_) async => http.Response('unavailable', 503));

    await expectLater(
      CoinGeckoRemoteDataSource(client: client).fetchTopCoins(),
      throwsA(isA<Exception>()),
    );
  });

  test('fetches and parses 24-hour price history', () async {
    const timestamp = 1767225600000;
    final client = MockClient((request) async {
      expect(request.url.path, '/api/v3/coins/bitcoin/market_chart');
      expect(request.url.queryParameters['vs_currency'], 'usd');
      expect(request.url.queryParameters['days'], '1');
      return http.Response(
        jsonEncode({
          'prices': [
            [timestamp, 100.5],
            [timestamp + 3600000, 105.25],
          ],
        }),
        200,
      );
    });

    final points = await CoinGeckoRemoteDataSource(client: client)
        .fetchPriceHistory('bitcoin');

    expect(points, hasLength(2));
    expect(points.first.time.millisecondsSinceEpoch, timestamp);
    expect(points.first.price, 100.5);
    expect(points.last.price, 105.25);
  });
}
