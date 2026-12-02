import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/models/stock.dart';
import '../../../core/services/market_feed_service.dart';
import 'market_state.dart';

class MarketCubit extends Cubit<MarketState> {
  final MarketFeedService _marketFeedService;

  StreamSubscription<StockQuote>? _subscription;

  MarketCubit(this._marketFeedService)
    : super(MarketState(quotes: _marketFeedService.currentPrices)) {
    _subscribeToMarketFeed();
    _marketFeedService.start();
  }

  void _subscribeToMarketFeed() {
    _subscription = _marketFeedService.priceStream.listen(
      _onPriceUpdate,
      onError: (error, stackTrace) {
        // Production implementation can expose a feed error state.
      },
    );
  }

  void _onPriceUpdate(StockQuote updatedQuote) {
    if (isClosed) return;

    final updatedQuotes = Map<String, StockQuote>.of(state.quotes);

    updatedQuotes[updatedQuote.symbol] = updatedQuote;

    emit(MarketState(quotes: Map.unmodifiable(updatedQuotes)));
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    await super.close();
  }
}
