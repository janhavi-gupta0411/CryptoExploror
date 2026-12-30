import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/coin.dart';
import '../cubit/coins_cubit.dart';
import '../cubit/coins_state.dart';
import '../widgets/coin_list_tile.dart';
import 'coin_detail_page.dart';

class CoinListPage extends StatefulWidget {
  const CoinListPage({super.key});

  @override
  State<CoinListPage> createState() => _CoinListPageState();
}

class _CoinListPageState extends State<CoinListPage> {
  final _searchController = TextEditingController();
  String _query = '';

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
          Expanded(
            child: BlocBuilder<CoinsCubit, CoinsState>(
              builder: (context, state) {
                if (state is CoinsLoading && state.previousCoins.isEmpty) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (state is CoinsSuccess) {
                  return _coinResults(
                    context,
                    state.coins,
                  );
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
                      notice: Text(
                        state.message,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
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
                    notice: const LinearProgressIndicator(),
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
    final filteredCoins = query.isEmpty
        ? coins
        : coins.where((coin) {
            return coin.name.toLowerCase().contains(query) ||
                coin.symbol.toLowerCase().contains(query);
          }).toList(growable: false);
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
            return Padding(
              padding: const EdgeInsets.all(16),
              child: notice,
            );
          }
          final coinIndex = index - noticeCount;
          final coin = filteredCoins[coinIndex];
          return CoinListTile(
            coin: coin,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => CoinDetailPage(coin: coin),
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
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: content,
      ),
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
