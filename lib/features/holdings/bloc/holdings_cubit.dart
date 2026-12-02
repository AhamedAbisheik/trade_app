import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/models/stock.dart';
import '../../market/bloc/market_cubit.dart';
import '../../trading/bloc/trading_cubit.dart';
import '../models/holding_view_data.dart';
import 'holdings_state.dart';

class HoldingsCubit extends Cubit<HoldingsState> {
  final TradingCubit _tradingCubit;
  final MarketCubit _marketCubit;

  late final StreamSubscription _tradingSubscription;
  late final StreamSubscription _marketSubscription;

  HoldingsCubit(this._tradingCubit, this._marketCubit)
    : super(const HoldingsState()) {
    _tradingSubscription = _tradingCubit.stream.listen((_) => refresh());

    _marketSubscription = _marketCubit.stream.listen((_) => refresh());

    refresh();
  }

  void refresh() {
    if (isClosed) return;

    final holdings = <HoldingViewData>[];

    for (final holding in _tradingCubit.state.holdings) {
      final stock = _findStock(holding.symbol);
      final quote = _marketCubit.state.quotes[holding.symbol];

      if (stock == null || quote == null) continue;

      holdings.add(
        HoldingViewData(holding: holding, stock: stock, quote: quote),
      );
    }

    _sortHoldings(holdings);

    emit(
      HoldingsState(
        holdings: List.unmodifiable(holdings),
        sortType: state.sortType,
      ),
    );
  }

  Stock? _findStock(String symbol) {
    for (final stock in AppConstants.stocks) {
      if (stock.symbol == symbol) return stock;
    }

    return null;
  }

  void changeSort(HoldingsSortType sortType) {
    final updated = [...state.holdings];

    _sortHoldings(updated, sortType: sortType);

    emit(
      HoldingsState(holdings: List.unmodifiable(updated), sortType: sortType),
    );
  }

  void _sortHoldings(
    List<HoldingViewData> holdings, {
    HoldingsSortType? sortType,
  }) {
    switch (sortType ?? state.sortType) {
      case HoldingsSortType.profitLoss:
        holdings.sort((a, b) => b.profitLossPaise.compareTo(a.profitLossPaise));
        break;

      case HoldingsSortType.symbol:
        holdings.sort((a, b) => a.stock.symbol.compareTo(b.stock.symbol));
        break;

      case HoldingsSortType.currentValue:
        holdings.sort(
          (a, b) => b.currentValuePaise.compareTo(a.currentValuePaise),
        );
        break;
    }
  }

  @override
  Future<void> close() async {
    await _tradingSubscription.cancel();
    await _marketSubscription.cancel();

    return super.close();
  }
}
