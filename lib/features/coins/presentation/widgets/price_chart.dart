import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../domain/entities/price_point.dart';
import '../../domain/usecases/get_coin_price_history.dart';
import 'shimmer_placeholder.dart';

class PriceChart extends StatefulWidget {
  const PriceChart({
    required this.coinId,
    required this.getPriceHistory,
    super.key,
  });

  final String coinId;
  final GetCoinPriceHistory getPriceHistory;

  @override
  State<PriceChart> createState() => _PriceChartState();
}

class _PriceChartState extends State<PriceChart> {
  late Future<List<PricePoint>> _history;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  @override
  void didUpdateWidget(covariant PriceChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.coinId != widget.coinId) _loadHistory();
  }

  void _loadHistory() {
    _history = widget.getPriceHistory(widget.coinId);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return FutureBuilder<List<PricePoint>>(
      future: _history,
      builder: (context, snapshot) {
        final isLoading = snapshot.connectionState == ConnectionState.waiting;
        return Card(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Price chart',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: colors.primaryContainer,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '24H',
                        style: Theme.of(context).textTheme.labelMedium
                            ?.copyWith(
                              color: colors.onPrimaryContainer,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Reload price chart',
                      onPressed: isLoading
                          ? null
                          : () => setState(_loadHistory),
                      icon: isLoading
                          ? ShimmerLoading(
                              child: Icon(Icons.refresh, color: colors.primary),
                            )
                          : const Icon(Icons.refresh),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 220,
                  child: _buildChart(context, snapshot, colors),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildChart(
    BuildContext context,
    AsyncSnapshot<List<PricePoint>> snapshot,
    ColorScheme colors,
  ) {
    if (snapshot.connectionState == ConnectionState.waiting) {
      return const _PriceChartSkeleton();
    }
    if (snapshot.hasError) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Price history is unavailable.',
              style: TextStyle(color: colors.onSurfaceVariant),
            ),
            TextButton.icon(
              onPressed: () => setState(_loadHistory),
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    final points = snapshot.data ?? const <PricePoint>[];
    if (points.length < 2) {
      return Center(
        child: Text(
          'Not enough 24-hour data to draw a chart.',
          textAlign: TextAlign.center,
          style: TextStyle(color: colors.onSurfaceVariant),
        ),
      );
    }

    return _PriceLineChart(points: points);
  }
}

class _PriceChartSkeleton extends StatelessWidget {
  const _PriceChartSkeleton();

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurface;
    return ShimmerLoading(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(42, 8, 8, 8),
        child: Column(
          children: [
            Expanded(
              child: CustomPaint(
                painter: _PriceChartSkeletonPainter(color),
                child: const SizedBox.expand(),
              ),
            ),
            const SizedBox(height: 12),
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                ShimmerPlaceholder(width: 34, height: 10, borderRadius: 5),
                ShimmerPlaceholder(width: 34, height: 10, borderRadius: 5),
                ShimmerPlaceholder(width: 34, height: 10, borderRadius: 5),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PriceChartSkeletonPainter extends CustomPainter {
  const _PriceChartSkeletonPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final guidePaint = Paint()
      ..color = color
      ..strokeWidth = 1;
    for (var index = 1; index <= 3; index++) {
      final y = size.height * index / 4;
      canvas.drawLine(
        Offset.zero.translate(0, y),
        Offset(size.width, y),
        guidePaint,
      );
    }

    final linePaint = Paint()
      ..color = color
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final path = Path()
      ..moveTo(0, size.height * 0.68)
      ..lineTo(size.width * 0.18, size.height * 0.56)
      ..lineTo(size.width * 0.34, size.height * 0.63)
      ..lineTo(size.width * 0.52, size.height * 0.34)
      ..lineTo(size.width * 0.7, size.height * 0.44)
      ..lineTo(size.width * 0.86, size.height * 0.22)
      ..lineTo(size.width, size.height * 0.3);
    canvas.drawPath(path, linePaint);
  }

  @override
  bool shouldRepaint(covariant _PriceChartSkeletonPainter oldDelegate) =>
      color != oldDelegate.color;
}

class _PriceLineChart extends StatelessWidget {
  const _PriceLineChart({required this.points});

  final List<PricePoint> points;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final prices = points.map((point) => point.price);
    final minPrice = prices.reduce((a, b) => math.min(a, b).toDouble());
    final maxPrice = prices.reduce((a, b) => math.max(a, b).toDouble());
    final spread = maxPrice - minPrice;
    final padding = spread == 0
        ? math.max(maxPrice.abs() * 0.02, 0.01).toDouble()
        : spread * 0.12;
    final minY = math.max(0.0, minPrice - padding);
    final maxY = maxPrice + padding;
    final yInterval = (maxY - minY) / 3;
    final maxX = (points.length - 1).toDouble();
    final xInterval = maxX <= 2 ? 1.0 : maxX / 2;
    final labeledXIndexes = {0, points.length ~/ 2, points.length - 1};
    final lineColor = colors.primary;
    final spots = [
      for (var index = 0; index < points.length; index++)
        FlSpot(index.toDouble(), points[index].price),
    ];

    return LineChart(
      LineChartData(
        minX: 0,
        maxX: maxX,
        minY: minY,
        maxY: maxY,
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: yInterval,
          getDrawingHorizontalLine: (_) => FlLine(
            color: colors.outlineVariant.withValues(alpha: 0.45),
            strokeWidth: 1,
          ),
        ),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 58,
              interval: yInterval,
              getTitlesWidget: (value, meta) => SideTitleWidget(
                meta: meta,
                child: Text(
                  _formatAxisPrice(value),
                  style: Theme.of(context).textTheme.labelSmall,
                ),
              ),
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 26,
              interval: xInterval,
              getTitlesWidget: (value, meta) {
                final index = value.round();
                if (index < 0 ||
                    index >= points.length ||
                    !labeledXIndexes.contains(index)) {
                  return const SizedBox.shrink();
                }
                return SideTitleWidget(
                  meta: meta,
                  child: Text(
                    _formatTime(points[index].time),
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                );
              },
            ),
          ),
        ),
        borderData: FlBorderData(show: false),
        lineTouchData: LineTouchData(
          handleBuiltInTouches: true,
          touchTooltipData: LineTouchTooltipData(
            getTooltipColor: (_) => colors.inverseSurface,
            getTooltipItems: (spots) => spots
                .map(
                  (spot) => LineTooltipItem(
                    '${_formatPrice(spot.y)}\n'
                    '${_formatTime(points[spot.spotIndex].time)}',
                    TextStyle(
                      color: colors.onInverseSurface,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                )
                .toList(),
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            preventCurveOverShooting: true,
            isStrokeCapRound: true,
            barWidth: 3,
            gradient: LinearGradient(
              colors: [lineColor, lineColor.withValues(alpha: 0.72)],
            ),
            dotData: const FlDotData(show: false),
            belowBarData: BarAreaData(
              show: true,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  lineColor.withValues(alpha: 0.2),
                  lineColor.withValues(alpha: 0.01),
                ],
              ),
            ),
          ),
        ],
      ),
      duration: const Duration(milliseconds: 250),
    );
  }
}

String _formatAxisPrice(double price) => price.abs() < 1000
    ? '\$${price.toStringAsFixed(price.abs() < 1 ? 3 : 2)}'
    : '\$${(price / 1000).toStringAsFixed(0)}k';

String _formatPrice(double price) {
  final decimals = price.abs() < 1 ? 4 : 2;
  return '\$${price.toStringAsFixed(decimals)}';
}

String _formatTime(DateTime time) {
  final localTime = time.toLocal();
  final hour = localTime.hour.toString().padLeft(2, '0');
  final minute = localTime.minute.toString().padLeft(2, '0');
  return '$hour:$minute';
}
