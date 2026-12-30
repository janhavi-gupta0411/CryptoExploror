import '../../domain/entities/coin.dart';

class CoinModel {
  const CoinModel({
    required this.id,
    required this.name,
    required this.symbol,
    required this.imageUrl,
    required this.currentPrice,
    required this.priceChangePercentage24h,
    required this.marketCapRank,
    required this.marketCap,
    required this.totalVolume,
    required this.high24h,
    required this.low24h,
  });

  factory CoinModel.fromJson(Map<String, dynamic> json) {
    return CoinModel(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? 'Unknown',
      symbol: json['symbol'] as String? ?? '',
      imageUrl: json['image'] as String? ?? '',
      currentPrice: (json['current_price'] as num?)?.toDouble(),
      priceChangePercentage24h:
          (json['price_change_percentage_24h'] as num?)?.toDouble(),
      marketCapRank: (json['market_cap_rank'] as num?)?.toInt(),
      marketCap: (json['market_cap'] as num?)?.toDouble(),
      totalVolume: (json['total_volume'] as num?)?.toDouble(),
      high24h: (json['high_24h'] as num?)?.toDouble(),
      low24h: (json['low_24h'] as num?)?.toDouble(),
    );
  }

  final String id;
  final String name;
  final String symbol;
  final String imageUrl;
  final double? currentPrice;
  final double? priceChangePercentage24h;
  final int? marketCapRank;
  final double? marketCap;
  final double? totalVolume;
  final double? high24h;
  final double? low24h;

  Coin toEntity() {
    return Coin(
      id: id,
      name: name,
      symbol: symbol,
      imageUrl: imageUrl,
      currentPrice: currentPrice,
      priceChangePercentage24h: priceChangePercentage24h,
      marketCapRank: marketCapRank,
      marketCap: marketCap,
      totalVolume: totalVolume,
      high24h: high24h,
      low24h: low24h,
    );
  }
}
