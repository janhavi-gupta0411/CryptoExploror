import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';

import '../../domain/entities/coin.dart';
import '../../domain/usecases/get_coin_price_history.dart';
import '../cubit/coins_cubit.dart';
import '../cubit/coins_state.dart';
import '../widgets/coin_list_tile.dart';
import 'coin_detail_page.dart';

class CoinListPage extends StatefulWidget {
  const CoinListPage({
    required this.getPriceHistory,
    required this.isDarkMode,
    required this.onToggleTheme,
    super.key,
  });

  final GetCoinPriceHistory getPriceHistory;
  final bool isDarkMode;
  final VoidCallback onToggleTheme;

  @override
  State<CoinListPage> createState() => _CoinListPageState();
}

class _CoinListPageState extends State<CoinListPage> {
  final _searchController = TextEditingController();
  String _query = '';
  _CoinSort _sortBy = _CoinSort.marketCap;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Icon(
              Icons.currency_bitcoin,
              size: 36,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(width: 8),
            const Text('Crypto Explorer'),
          ],
        ),
        actions: [
          IconButton(
            tooltip: widget.isDarkMode
                ? 'Switch to light theme'
                : 'Switch to dark theme',
            onPressed: widget.onToggleTheme,
            icon: Icon(widget.isDarkMode ? Icons.light_mode : Icons.dark_mode),
          ),
          BlocBuilder<CoinsCubit, CoinsState>(
            builder: (context, state) {
              final isLoading = state is CoinsLoading;
              return IconButton(
                tooltip: isLoading ? 'Refreshing coins' : 'Refresh coins',
                onPressed: isLoading
                    ? null
                    : () => context.read<CoinsCubit>().loadCoins(),
                icon: isLoading
                    ? LoadingAnimationWidget.staggeredDotsWave(
                        color: Theme.of(context).colorScheme.primary,
                        size: 28,
                      )
                    : const Icon(Icons.refresh),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _searchController,
              onChanged: (value) => setState(() => _query = value.trim()),
              decoration: InputDecoration(
                hintText: 'Search cryptocurrencies',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Clear search',
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _query = '');
                        },
                        icon: const Icon(Icons.clear),
                      ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Row(
              children: [
                Text(
                  'Top 20 coins',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const Spacer(),
                Text('Sort by', style: Theme.of(context).textTheme.labelLarge),
                const SizedBox(width: 8),
                PopupMenuButton<_CoinSort>(
                  tooltip: 'Sort coins',
                  onSelected: (sortBy) => setState(() => _sortBy = sortBy),
                  itemBuilder: (context) => const [
                    PopupMenuItem(
                      value: _CoinSort.marketCap,
                      child: Text('Market cap (high to low)'),
                    ),
                    PopupMenuItem(
                      value: _CoinSort.price,
                      child: Text('Price (high to low)'),
                    ),
                  ],
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: Theme.of(context).colorScheme.outline,
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.sort, size: 18),
                          const SizedBox(width: 6),
                          Text(
                            _sortBy == _CoinSort.marketCap
                                ? 'Market cap'
                                : 'Price',
                          ),
                          const SizedBox(width: 4),
                          const Icon(Icons.arrow_downward, size: 16),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: BlocBuilder<CoinsCubit, CoinsState>(
              builder: (context, state) {
                if (state is CoinsLoading && state.previousCoins.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        LoadingAnimationWidget.staggeredDotsWave(
                          color: Theme.of(context).colorScheme.primary,
                          size: 64,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Loading market data...',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  );
                }
                if (state is CoinsSuccess) {
                  return _coinResults(context, state.coins);
                }
                if (state is CoinsEmpty) {
                  return _message(
                    context,
                    const Text('No cryptocurrencies were found.'),
                    canRefresh: true,
                  );
                }
                if (state is CoinsError) {
                  if (state.previousCoins.isNotEmpty) {
                    return _coinResults(
                      context,
                      state.previousCoins,
                      notice: _ErrorNotice(
                        state.message,
                        onRetry: () => context.read<CoinsCubit>().loadCoins(),
                      ),
                    );
                  }
                  return _message(
                    context,
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(state.message, textAlign: TextAlign.center),
                        const SizedBox(height: 12),
                        FilledButton(
                          onPressed: () =>
                              context.read<CoinsCubit>().loadCoins(),
                          child: const Text('Try again'),
                        ),
                      ],
                    ),
                  );
                }
                if (state is CoinsLoading) {
                  return _coinResults(
                    context,
                    state.previousCoins,
                    notice: SizedBox(
                      height: 56,
                      child: Center(
                        child: LoadingAnimationWidget.staggeredDotsWave(
                          color: Theme.of(context).colorScheme.primary,
                          size: 40,
                        ),
                      ),
                    ),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _coinResults(
    BuildContext context,
    List<Coin> coins, {
    Widget? notice,
  }) {
    final query = _query.toLowerCase();
    final sortedCoins = List<Coin>.of(coins)
      ..sort((a, b) {
        final aValue = _sortBy == _CoinSort.marketCap
            ? a.marketCap
            : a.currentPrice;
        final bValue = _sortBy == _CoinSort.marketCap
            ? b.marketCap
            : b.currentPrice;
        if (aValue == null) return bValue == null ? 0 : 1;
        if (bValue == null) return -1;
        return bValue.compareTo(aValue);
      });
    final filteredCoins = query.isEmpty
        ? sortedCoins
        : sortedCoins
              .where((coin) {
                return coin.name.toLowerCase().contains(query) ||
                    coin.symbol.toLowerCase().contains(query);
              })
              .toList(growable: false);
    if (filteredCoins.isEmpty) {
      return _message(
        context,
        Text(
          query.isEmpty
              ? 'No cryptocurrencies were found.'
              : 'No cryptocurrencies match "$_query".',
        ),
      );
    }

    final noticeCount = notice == null ? 0 : 1;
    return RefreshIndicator(
      onRefresh: context.read<CoinsCubit>().loadCoins,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: filteredCoins.length + noticeCount,
        itemBuilder: (context, index) {
          if (notice != null && index == 0) {
            return Padding(padding: const EdgeInsets.all(16), child: notice);
          }
          final coinIndex = index - noticeCount;
          final coin = filteredCoins[coinIndex];
          return CoinListTile(
            coin: coin,
            rank: coin.marketCapRank ?? coins.indexOf(coin) + 1,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => CoinDetailPage(
                  coin: coin,
                  getPriceHistory: widget.getPriceHistory,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _message(
    BuildContext context,
    Widget content, {
    bool canRefresh = false,
  }) {
    final child = Center(
      child: Padding(padding: const EdgeInsets.all(24), child: content),
    );
    if (!canRefresh) return child;
    return RefreshIndicator(
      onRefresh: context.read<CoinsCubit>().loadCoins,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(
            height: MediaQuery.sizeOf(context).height * 0.7,
            child: child,
          ),
        ],
      ),
    );
  }
}

enum _CoinSort { marketCap, price }

class _ErrorNotice extends StatelessWidget {
  const _ErrorNotice(this.message, {required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      color: colors.errorContainer,
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Icon(Icons.cloud_off_outlined, color: colors.onErrorContainer),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: TextStyle(color: colors.onErrorContainer),
              ),
            ),
            TextButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
