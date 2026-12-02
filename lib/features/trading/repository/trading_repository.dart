import 'dart:convert';

import 'package:hive/hive.dart';

import '../../../core/constants/app_constants.dart';
import '../models/trading_models.dart';

class TradingRepository {
  final Box<String> _box;

  static const String _key = 'trading_snapshot';

  TradingRepository(this._box);

  Future<Map<String, dynamic>> load() async {
    final raw = _box.get(_key);

    if (raw == null) {
      return {
        'balance': AppConstants.initialWalletBalancePaise,
        'holdings': <Holding>[],
        'orders': <TradeOrder>[],
      };
    }

    final data = jsonDecode(raw) as Map<String, dynamic>;

    final holdings = (data['holdings'] as List).map((item) {
      return Holding(
        symbol: item['symbol'] as String,
        quantity: item['quantity'] as int,
        averagePricePaise: item['averagePricePaise'] as int,
      );
    }).toList();

    final orders = (data['orders'] as List).map((item) {
      return TradeOrder(
        id: item['id'] as String,
        symbol: item['symbol'] as String,
        side: OrderSide.values.byName(item['side'] as String),
        quantity: item['quantity'] as int,
        executionPricePaise: item['executionPricePaise'] as int,
        totalValuePaise: item['totalValuePaise'] as int,
        executedAt: DateTime.parse(item['executedAt'] as String),
      );
    }).toList();

    return {
      'balance': data['balance'] as int,
      'holdings': holdings,
      'orders': orders,
    };
  }

  Future<void> save({
    required int balance,
    required List<Holding> holdings,
    required List<TradeOrder> orders,
  }) async {
    final data = {
      'balance': balance,
      'holdings': holdings.map((holding) {
        return {
          'symbol': holding.symbol,
          'quantity': holding.quantity,
          'averagePricePaise': holding.averagePricePaise,
        };
      }).toList(),
      'orders': orders.map((order) {
        return {
          'id': order.id,
          'symbol': order.symbol,
          'side': order.side.name,
          'quantity': order.quantity,
          'executionPricePaise': order.executionPricePaise,
          'totalValuePaise': order.totalValuePaise,
          'executedAt': order.executedAt.toIso8601String(),
        };
      }).toList(),
    };

    await _box.put(_key, jsonEncode(data));
  }
}
