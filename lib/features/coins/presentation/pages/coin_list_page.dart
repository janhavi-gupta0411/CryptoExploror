import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/coin.dart';
import '../cubit/coins_cubit.dart';
import '../cubit/coins_state.dart';
import '../widgets/coin_list_tile.dart';
import 'coin_detail_page.dart';

class CoinListPage extends StatelessWidget {
  const CoinListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Crypto Explorer')),
      body: BlocBuilder<CoinsCubit, CoinsState>(
        builder: (context, state) {
          if (state is CoinsLoading && state.previousCoins.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is CoinsSuccess) {
            return _coinList(context, state.coins);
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
              return _coinList(
                context,
                state.previousCoins,
                notice: Text(
                  state.message,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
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
                    onPressed: () => context.read<CoinsCubit>().loadCoins(),
                    child: const Text('Try again'),
                  ),
                ],
              ),
            );
          }
          if (state is CoinsLoading) {
            return _coinList(
              context,
              state.previousCoins,
              notice: const LinearProgressIndicator(),
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _coinList(
    BuildContext context,
    List<Coin> coins, {
    Widget? notice,
  }) {
    return RefreshIndicator(
      onRefresh: context.read<CoinsCubit>().loadCoins,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: coins.length + (notice == null ? 0 : 1),
        itemBuilder: (context, index) {
          if (notice != null && index == 0) {
            return Padding(
              padding: const EdgeInsets.all(16),
              child: notice,
            );
          }
          final coin = coins[index - (notice == null ? 0 : 1)];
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
