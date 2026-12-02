import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/services/market_feed_service.dart';
import '../models/trading_models.dart';
import '../models/trading_state.dart';
import '../repository/trading_repository.dart';

class TradingCubit extends Cubit<TradingState> {
  final TradingRepository _repository;
  final MarketFeedService _marketFeed;

  bool _processing = false;

  TradingCubit(this._repository, this._marketFeed)
    : super(const TradingState());

  Future<void> initialize() async {
    try {
      final data = await _repository.load();

      if (isClosed) return;

      emit(
        TradingState(
          walletBalancePaise: data['balance'] as int,
          holdings: List<Holding>.unmodifiable(
            data['holdings'] as List<Holding>,
          ),
          orders: List<TradeOrder>.unmodifiable(
            data['orders'] as List<TradeOrder>,
          ),
          isLoading: false,
        ),
      );
    } catch (error) {
      if (isClosed) return;

      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: 'Unable to load trading data: $error',
        ),
      );
    }
  }

  Future<bool> placeOrder({
    required String symbol,
    required OrderSide side,
    required int quantity,
  }) async {
    if (_processing || state.isLoading) return false;

    if (quantity <= 0) {
      emit(state.copyWith(errorMessage: 'Quantity must be greater than zero.'));
      return false;
    }

    final quote = _marketFeed.currentPrices[symbol];

    if (quote == null || quote.ltpPaise <= 0) {
      emit(state.copyWith(errorMessage: 'Latest stock price is unavailable.'));
      return false;
    }

    final executionPrice = quote.ltpPaise;
    final orderValue = quantity * executionPrice;

    final existingHolding = state.holdingFor(symbol);

    if (side == OrderSide.buy && orderValue > state.walletBalancePaise) {
      emit(state.copyWith(errorMessage: 'Insufficient wallet balance.'));
      return false;
    }

    if (side == OrderSide.sell &&
        (existingHolding == null || existingHolding.quantity < quantity)) {
      emit(state.copyWith(errorMessage: 'Insufficient stock quantity.'));
      return false;
    }

    _processing = true;

    emit(
      state.copyWith(
        isSubmitting: true,
        clearError: true,
        clearLastOrder: true,
      ),
    );

    try {
      var newBalance = state.walletBalancePaise;
      final updatedHoldings = [...state.holdings];

      if (side == OrderSide.buy) {
        newBalance -= orderValue;

        final oldQuantity = existingHolding?.quantity ?? 0;
        final oldInvestment = existingHolding?.investedValuePaise ?? 0;

        final totalQuantity = oldQuantity + quantity;

        final newAveragePrice = (oldInvestment + orderValue) ~/ totalQuantity;

        final newHolding = Holding(
          symbol: symbol,
          quantity: totalQuantity,
          averagePricePaise: newAveragePrice,
        );

        updatedHoldings.removeWhere((holding) => holding.symbol == symbol);

        updatedHoldings.add(newHolding);
      } else {
        newBalance += orderValue;

        final remainingQuantity = existingHolding!.quantity - quantity;

        updatedHoldings.removeWhere((holding) => holding.symbol == symbol);

        if (remainingQuantity > 0) {
          updatedHoldings.add(
            Holding(
              symbol: symbol,
              quantity: remainingQuantity,
              averagePricePaise: existingHolding.averagePricePaise,
            ),
          );
        }
      }

      final order = TradeOrder(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        symbol: symbol,
        side: side,
        quantity: quantity,
        executionPricePaise: executionPrice,
        totalValuePaise: orderValue,
        executedAt: DateTime.now(),
      );

      final updatedOrders = [order, ...state.orders];

      // Persist the complete transaction before publishing success.
      await _repository.save(
        balance: newBalance,
        holdings: updatedHoldings,
        orders: updatedOrders,
      );

      if (isClosed) return false;

      emit(
        state.copyWith(
          walletBalancePaise: newBalance,
          holdings: List.unmodifiable(updatedHoldings),
          orders: List.unmodifiable(updatedOrders),
          isSubmitting: false,
          lastExecutedOrder: order,
          clearError: true,
        ),
      );

      return true;
    } catch (error) {
      if (!isClosed) {
        emit(
          state.copyWith(
            isSubmitting: false,
            errorMessage: 'Order failed. Please try again.',
          ),
        );
      }

      return false;
    } finally {
      _processing = false;
    }
  }
}
