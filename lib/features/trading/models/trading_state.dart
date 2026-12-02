import 'package:equatable/equatable.dart';

import 'trading_models.dart';

class TradingState extends Equatable {
  final int walletBalancePaise;
  final List<Holding> holdings;
  final List<TradeOrder> orders;
  final bool isLoading;
  final bool isSubmitting;
  final String? errorMessage;
  final TradeOrder? lastExecutedOrder;

  const TradingState({
    this.walletBalancePaise = 0,
    this.holdings = const [],
    this.orders = const [],
    this.isLoading = true,
    this.isSubmitting = false,
    this.errorMessage,
    this.lastExecutedOrder,
  });

  Holding? holdingFor(String symbol) {
    for (final holding in holdings) {
      if (holding.symbol == symbol) return holding;
    }

    return null;
  }

  TradingState copyWith({
    int? walletBalancePaise,
    List<Holding>? holdings,
    List<TradeOrder>? orders,
    bool? isLoading,
    bool? isSubmitting,
    String? errorMessage,
    bool clearError = false,
    TradeOrder? lastExecutedOrder,
    bool clearLastOrder = false,
  }) {
    return TradingState(
      walletBalancePaise: walletBalancePaise ?? this.walletBalancePaise,
      holdings: holdings ?? this.holdings,
      orders: orders ?? this.orders,
      isLoading: isLoading ?? this.isLoading,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      lastExecutedOrder: clearLastOrder
          ? null
          : lastExecutedOrder ?? this.lastExecutedOrder,
    );
  }

  @override
  List<Object?> get props => [
    walletBalancePaise,
    holdings,
    orders,
    isLoading,
    isSubmitting,
    errorMessage,
    lastExecutedOrder,
  ];
}
