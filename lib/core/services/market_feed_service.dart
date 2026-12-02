import 'dart:async';
import 'dart:math';

import '../constants/app_constants.dart';
import '../models/stock.dart';

class MarketFeedService {
  MarketFeedService() {
    _initializePrices();
  }

  final Random _random = Random();

  final StreamController<StockQuote> _controller =
      StreamController<StockQuote>.broadcast();

  final Map<String, StockQuote> _prices = {};

  Timer? _timer;
  int _stockIndex = 0;

  Stream<StockQuote> get priceStream => _controller.stream;

  Map<String, StockQuote> get currentPrices => Map.unmodifiable(_prices);

  void _initializePrices() {
    for (final stock in AppConstants.stocks) {
      _prices[stock.symbol] = StockQuote(
        symbol: stock.symbol,
        ltpPaise: stock.initialPricePaise,
        previousClosePaise: stock.initialPricePaise,
        previousTickPaise: stock.initialPricePaise,
      );
    }
  }

  void start() {
    if (_timer != null) return;

    _timer = Timer.periodic(
      const Duration(milliseconds: AppConstants.marketTickIntervalMs),
      (_) => _generateTick(),
    );
  }

  void _generateTick() {
    if (_controller.isClosed || AppConstants.stocks.isEmpty) return;

    // Round-robin: each stock receives one tick every 200ms.
    final stock = AppConstants.stocks[_stockIndex];

    _stockIndex = (_stockIndex + 1) % AppConstants.stocks.length;

    final currentQuote = _prices[stock.symbol];

    if (currentQuote == null) return;

    // Simulate a small price movement in paise.
    final movement = _random.nextInt(41) - 20;

    final newPrice = max(1, currentQuote.ltpPaise + movement);

    final updatedQuote = StockQuote(
      symbol: stock.symbol,
      ltpPaise: newPrice,
      previousClosePaise: currentQuote.previousClosePaise,
      previousTickPaise: currentQuote.ltpPaise,
    );

    _prices[stock.symbol] = updatedQuote;

    _controller.add(updatedQuote);
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
  }

  Future<void> dispose() async {
    stop();
    await _controller.close();
  }
}
