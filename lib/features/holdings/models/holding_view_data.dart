import 'package:equatable/equatable.dart';

import '../../../core/models/stock.dart';
import '../../trading/models/trading_models.dart';

class HoldingViewData extends Equatable {
  final Holding holding;
  final Stock stock;
  final StockQuote quote;

  const HoldingViewData({
    required this.holding,
    required this.stock,
    required this.quote,
  });

  int get investedValuePaise => holding.quantity * holding.averagePricePaise;

  int get currentValuePaise => holding.quantity * quote.ltpPaise;

  int get profitLossPaise => currentValuePaise - investedValuePaise;

  double get profitLossPercent {
    if (investedValuePaise == 0) return 0;

    return profitLossPaise / investedValuePaise * 100;
  }

  @override
  List<Object?> get props => [holding, stock, quote];
}
