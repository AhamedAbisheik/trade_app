import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'app/app.dart';
import 'core/services/market_feed_service.dart';
import 'features/market/bloc/market_cubit.dart';
import 'features/trading/bloc/trading_cubit.dart';
import 'features/trading/repository/trading_repository.dart';
import 'features/watchlist/bloc/watchlist_cubit.dart';
import 'features/watchlist/repository/watchlist_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();

  final watchlistBox = await Hive.openBox<String>('trading_watchlists');

  final tradingBox = await Hive.openBox<String>('trading_data');

  final marketFeedService = MarketFeedService();

  final watchlistRepository = WatchlistRepository(watchlistBox);

  final tradingRepository = TradingRepository(tradingBox);

  runApp(
    MultiRepositoryProvider(
      providers: [
        RepositoryProvider<MarketFeedService>.value(value: marketFeedService),
        RepositoryProvider<WatchlistRepository>.value(
          value: watchlistRepository,
        ),
        RepositoryProvider<TradingRepository>.value(value: tradingRepository),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => MarketCubit(marketFeedService)),
          BlocProvider(
            create: (_) => WatchlistCubit(watchlistRepository)..initialize(),
          ),
          BlocProvider(
            create: (_) =>
                TradingCubit(tradingRepository, marketFeedService)
                  ..initialize(),
          ),
        ],
        child: const TradingApp(),
      ),
    ),
  );
}
