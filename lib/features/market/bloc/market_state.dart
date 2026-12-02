import 'package:equatable/equatable.dart';

import '../../../core/models/stock.dart';

class MarketState extends Equatable {
  final Map<String, StockQuote> quotes;

  const MarketState({required this.quotes});

  StockQuote? quoteFor(String symbol) => quotes[symbol];

  @override
  List<Object?> get props => [quotes];
}
