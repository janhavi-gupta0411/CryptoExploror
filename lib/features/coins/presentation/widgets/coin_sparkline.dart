import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../domain/entities/coin.dart';

class CoinSparkline extends StatelessWidget {
  const CoinSparkline({required this.coin, super.key});

  final Coin coin;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final prices = coin.sparklinePrices;
    if (prices.length < 2) {
      return Tooltip(
        message: '7-day price trend unavailable',
        child: SizedBox(
          width: 64,
          height: 36,
          child: Icon(
            Icons.show_chart,
            color: colors.onSurfaceVariant,
            size: 22,
          ),
        ),
      );
    }

    final minPrice = prices.reduce((a, b) => math.min(a, b).toDouble());
    final maxPrice = prices.reduce((a, b) => math.max(a, b).toDouble());
    final spread = maxPrice - minPrice;
    final padding = spread == 0
        ? math.max(maxPrice.abs() * 0.02, 0.01).toDouble()
        : spread * 0.12;
    final lineColor = prices.last >= prices.first
        ? Colors.green.shade600
        : Colors.red.shade600;

    return Tooltip(
      message: '7-day price trend',
      child: SizedBox(
        width: 64,
        height: 36,
        child: LineChart(
          LineChartData(
            minX: 0,
            maxX: (prices.length - 1).toDouble(),
            minY: math.max(0.0, minPrice - padding),
            maxY: maxPrice + padding,
            titlesData: const FlTitlesData(show: false),
            gridData: const FlGridData(show: false),
            borderData: FlBorderData(show: false),
            lineTouchData: const LineTouchData(enabled: false),
            lineBarsData: [
              LineChartBarData(
                spots: [
                  for (var index = 0; index < prices.length; index++)
                    FlSpot(index.toDouble(), prices[index]),
                ],
                isCurved: true,
                isStrokeCapRound: true,
                barWidth: 2,
                color: lineColor,
                dotData: const FlDotData(show: false),
                belowBarData: BarAreaData(
                  show: true,
                  color: lineColor.withValues(alpha: 0.12),
                ),
              ),
            ],
          ),
          duration: const Duration(milliseconds: 200),
        ),
      ),
    );
  }
}
