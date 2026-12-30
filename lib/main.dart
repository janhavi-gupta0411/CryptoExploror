import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;

import 'features/coins/data/datasources/coingecko_remote_data_source.dart';
import 'features/coins/data/repositories/coin_repository_impl.dart';
import 'features/coins/domain/usecases/get_coin_price_history.dart';
import 'features/coins/domain/usecases/get_top_coins.dart';
import 'features/coins/presentation/cubit/coins_cubit.dart';
import 'features/coins/presentation/pages/coin_list_page.dart';

void main() {
  final client = http.Client();
  final dataSource = CoinGeckoRemoteDataSource(client: client);
  final repository = CoinRepositoryImpl(dataSource: dataSource);
  final getTopCoins = GetTopCoins(repository);
  final getPriceHistory = GetCoinPriceHistory(repository);

  runApp(
    CryptoExplorerApp(
      getTopCoins: getTopCoins,
      getPriceHistory: getPriceHistory,
    ),
  );
}

class CryptoExplorerApp extends StatefulWidget {
  const CryptoExplorerApp({
    required this.getTopCoins,
    required this.getPriceHistory,
    super.key,
  });

  final GetTopCoins getTopCoins;
  final GetCoinPriceHistory getPriceHistory;

  @override
  State<CryptoExplorerApp> createState() => _CryptoExplorerAppState();
}

class _CryptoExplorerAppState extends State<CryptoExplorerApp> {
  ThemeMode _themeMode = ThemeMode.light;

  void _toggleTheme() {
    setState(() {
      _themeMode = _themeMode == ThemeMode.light
          ? ThemeMode.dark
          : ThemeMode.light;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Crypto Explorer',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF6750A4)),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6750A4),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      themeMode: _themeMode,
      home: BlocProvider(
        create: (_) => CoinsCubit(widget.getTopCoins)..loadCoins(),
        child: CoinListPage(
          getPriceHistory: widget.getPriceHistory,
          isDarkMode: _themeMode == ThemeMode.dark,
          onToggleTheme: _toggleTheme,
        ),
      ),
    );
  }
}
