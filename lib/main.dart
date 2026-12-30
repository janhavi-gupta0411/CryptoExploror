import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;

import 'features/coins/data/datasources/coingecko_remote_data_source.dart';
import 'features/coins/data/repositories/coin_repository_impl.dart';
import 'features/coins/domain/usecases/get_top_coins.dart';
import 'features/coins/presentation/cubit/coins_cubit.dart';
import 'features/coins/presentation/pages/coin_list_page.dart';

void main() {
  final client = http.Client();
  final dataSource = CoinGeckoRemoteDataSource(client: client);
  final repository = CoinRepositoryImpl(dataSource: dataSource);
  final getTopCoins = GetTopCoins(repository);

  runApp(CryptoExplorerApp(getTopCoins: getTopCoins));
}

class CryptoExplorerApp extends StatelessWidget {
  const CryptoExplorerApp({required this.getTopCoins, super.key});

  final GetTopCoins getTopCoins;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Crypto Explorer',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF6750A4)),
        useMaterial3: true,
      ),
      home: BlocProvider(
        create: (_) => CoinsCubit(getTopCoins)..loadCoins(),
        child: const CoinListPage(),
      ),
    );
  }
}
