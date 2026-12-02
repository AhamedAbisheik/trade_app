import 'package:equatable/equatable.dart';

import '../models/holding_view_data.dart';

enum HoldingsSortType { profitLoss, symbol, currentValue }

class HoldingsState extends Equatable {
  final List<HoldingViewData> holdings;
  final HoldingsSortType sortType;

  const HoldingsState({
    this.holdings = const [],
    this.sortType = HoldingsSortType.profitLoss,
  });

  int get totalInvestedPaise {
    return holdings.fold(0, (sum, item) => sum + item.investedValuePaise);
  }

  int get totalCurrentValuePaise {
    return holdings.fold(0, (sum, item) => sum + item.currentValuePaise);
  }

  int get totalProfitLossPaise => totalCurrentValuePaise - totalInvestedPaise;

  double get totalProfitLossPercent {
    if (totalInvestedPaise == 0) return 0;

    return totalProfitLossPaise / totalInvestedPaise * 100;
  }

  @override
  List<Object?> get props => [holdings, sortType];
}
