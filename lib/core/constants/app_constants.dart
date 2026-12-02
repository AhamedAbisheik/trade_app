import '../models/stock.dart';

class AppConstants {
  AppConstants._();

  static const int initialWalletBalancePaise = 100000000;

  // 5 ticks per second per stock.
  // 10 stocks = approximately 50 ticks per second.
  static const int marketTickIntervalMs = 20;

  static const List<Stock> stocks = [
    Stock(
      symbol: 'RELIANCE',
      companyName: 'Reliance Industries',
      initialPricePaise: 125000,
    ),
    Stock(
      symbol: 'TCS',
      companyName: 'Tata Consultancy Services',
      initialPricePaise: 345000,
    ),
    Stock(symbol: 'INFY', companyName: 'Infosys', initialPricePaise: 185000),
    Stock(
      symbol: 'HDFCBANK',
      companyName: 'HDFC Bank',
      initialPricePaise: 175000,
    ),
    Stock(
      symbol: 'ICICIBANK',
      companyName: 'ICICI Bank',
      initialPricePaise: 135000,
    ),
    Stock(
      symbol: 'SBIN',
      companyName: 'State Bank of India',
      initialPricePaise: 85000,
    ),
    Stock(symbol: 'ITC', companyName: 'ITC Limited', initialPricePaise: 45000),
    Stock(
      symbol: 'LT',
      companyName: 'Larsen & Toubro',
      initialPricePaise: 380000,
    ),
    Stock(
      symbol: 'BHARTIARTL',
      companyName: 'Bharti Airtel',
      initialPricePaise: 165000,
    ),
    Stock(
      symbol: 'AXISBANK',
      companyName: 'Axis Bank',
      initialPricePaise: 115000,
    ),
  ];
}
