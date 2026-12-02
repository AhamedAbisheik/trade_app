import 'package:equatable/equatable.dart';

enum OrderSide { buy, sell }

class Holding extends Equatable {
  final String symbol;
  final int quantity;
  final int averagePricePaise;

  const Holding({
    required this.symbol,
    required this.quantity,
    required this.averagePricePaise,
  });

  int get investedValuePaise => quantity * averagePricePaise;

  @override
  List<Object?> get props => [symbol, quantity, averagePricePaise];
}

class TradeOrder extends Equatable {
  final String id;
  final String symbol;
  final OrderSide side;
  final int quantity;
  final int executionPricePaise;
  final int totalValuePaise;
  final DateTime executedAt;

  const TradeOrder({
    required this.id,
    required this.symbol,
    required this.side,
    required this.quantity,
    required this.executionPricePaise,
    required this.totalValuePaise,
    required this.executedAt,
  });

  @override
  List<Object?> get props => [
    id,
    symbol,
    side,
    quantity,
    executionPricePaise,
    totalValuePaise,
    executedAt,
  ];
}
