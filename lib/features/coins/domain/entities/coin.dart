class Coin {
  const Coin({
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
    this.sparklinePrices = const [],
  });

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
  final List<double> sparklinePrices;
}
