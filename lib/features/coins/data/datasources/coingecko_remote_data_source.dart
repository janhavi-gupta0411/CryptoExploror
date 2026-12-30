import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/coin_model.dart';
import '../models/price_point_model.dart';

class CoinGeckoRemoteDataSource {
  const CoinGeckoRemoteDataSource({required http.Client client})
    : _client = client;

  final http.Client _client;

  Future<List<CoinModel>> fetchTopCoins() async {
    final uri = Uri.https('api.coingecko.com', '/api/v3/coins/markets', const {
      'vs_currency': 'usd',
      'order': 'market_cap_desc',
      'per_page': '20',
      'page': '1',
      'sparkline': 'true',
      'price_change_percentage': '24h',
    });
    final response = await _client.get(uri);

    if (response.statusCode != 200) {
      throw Exception('CoinGecko returned status ${response.statusCode}.');
    }

    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    if (decoded is! List) {
      throw const FormatException('Expected a list of coins from CoinGecko.');
    }

    return decoded
        .take(20)
        .map((item) {
          if (item is! Map<String, dynamic>) {
            throw const FormatException('CoinGecko returned an invalid coin.');
          }
          return CoinModel.fromJson(item);
        })
        .toList(growable: false);
  }

  Future<List<PricePointModel>> fetchPriceHistory(String coinId) async {
    final uri = Uri.https(
      'api.coingecko.com',
      '/api/v3/coins/${Uri.encodeComponent(coinId)}/market_chart',
      const {'vs_currency': 'usd', 'days': '1'},
    );
    final response = await _client.get(uri);

    if (response.statusCode != 200) {
      throw Exception('CoinGecko returned status ${response.statusCode}.');
    }

    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Expected price history from CoinGecko.');
    }

    final prices = decoded['prices'];
    if (prices is! List) {
      throw const FormatException('CoinGecko returned invalid price history.');
    }

    return prices.map((item) {
      if (item is! List) {
        throw const FormatException('CoinGecko returned an invalid price point.');
      }
      return PricePointModel.fromJson(item);
    }).toList(growable: false);
  }
}
