import '../../domain/entities/price_point.dart';

class PricePointModel {
  const PricePointModel({required this.time, required this.price});

  factory PricePointModel.fromJson(List<dynamic> json) {
    if (json.length < 2 || json[0] is! num || json[1] is! num) {
      throw const FormatException('CoinGecko returned an invalid price point.');
    }

    return PricePointModel(
      time: DateTime.fromMillisecondsSinceEpoch(
        (json[0] as num).toInt(),
        isUtc: true,
      ),
      price: (json[1] as num).toDouble(),
    );
  }

  final DateTime time;
  final double price;

  PricePoint toEntity() => PricePoint(time: time, price: price);
}
