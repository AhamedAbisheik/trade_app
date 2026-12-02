import 'package:equatable/equatable.dart';

class Stock extends Equatable {
  final String symbol;
  final String companyName;
  final int initialPricePaise;

  const Stock({
    required this.symbol,
    required this.companyName,
    required this.initialPricePaise,
  });

  @override
  List<Object?> get props => [symbol, companyName, initialPricePaise];
}

class StockQuote extends Equatable {
  final String symbol;
  final int ltpPaise;
  final int previousClosePaise;
  final int previousTickPaise;

  const StockQuote({
    required this.symbol,
    required this.ltpPaise,
    required this.previousClosePaise,
    required this.previousTickPaise,
  });

  int get changePaise => ltpPaise - previousClosePaise;

  double get changePercent {
    if (previousClosePaise == 0) return 0;

    return (changePaise / previousClosePaise) * 100;
  }

  bool get isPriceUp => ltpPaise > previousTickPaise;

  bool get isPriceDown => ltpPaise < previousTickPaise;

  StockQuote copyWith({int? ltpPaise, int? previousTickPaise}) {
    return StockQuote(
      symbol: symbol,
      ltpPaise: ltpPaise ?? this.ltpPaise,
      previousClosePaise: previousClosePaise,
      previousTickPaise: previousTickPaise ?? this.previousTickPaise,
    );
  }

  @override
  List<Object?> get props => [
    symbol,
    ltpPaise,
    previousClosePaise,
    previousTickPaise,
  ];
}
