import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trade_app/features/trading/models/trading_state.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/money_utils.dart';
import '../../market/bloc/market_cubit.dart';
import '../../market/bloc/market_state.dart';
import '../bloc/trading_cubit.dart';
import '../models/trading_models.dart';
import 'order_confirmation_screen.dart';

class TradingTicketScreen extends StatefulWidget {
  final String symbol;

  const TradingTicketScreen({super.key, required this.symbol});

  @override
  State<TradingTicketScreen> createState() => _TradingTicketScreenState();
}

class _TradingTicketScreenState extends State<TradingTicketScreen> {
  final TextEditingController _quantityController = TextEditingController(
    text: '1',
  );

  OrderSide _side = OrderSide.buy;

  int get _quantity => int.tryParse(_quantityController.text.trim()) ?? 0;

  @override
  void dispose() {
    _quantityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final stock = AppConstants.stocks.firstWhere(
      (item) => item.symbol == widget.symbol,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Order Ticket')),
      body: BlocBuilder<TradingCubit, TradingState>(
        builder: (context, tradingState) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                stock.symbol,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                stock.companyName,
                style: const TextStyle(color: AppTheme.secondaryText),
              ),
              const SizedBox(height: 24),

              _buildLivePrice(),

              const SizedBox(height: 24),

              SegmentedButton<OrderSide>(
                segments: const [
                  ButtonSegment(
                    value: OrderSide.buy,
                    label: Text('BUY'),
                    icon: Icon(Icons.trending_up),
                  ),
                  ButtonSegment(
                    value: OrderSide.sell,
                    label: Text('SELL'),
                    icon: Icon(Icons.trending_down),
                  ),
                ],
                selected: {_side},
                onSelectionChanged: (selection) {
                  setState(() {
                    _side = selection.first;
                  });
                },
              ),

              const SizedBox(height: 24),

              const Text(
                'Quantity',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),

              const SizedBox(height: 8),

              TextField(
                controller: _quantityController,
                keyboardType: TextInputType.number,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  hintText: 'Enter quantity',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.numbers),
                ),
              ),

              const SizedBox(height: 20),

              _buildOrderSummary(),

              const SizedBox(height: 16),

              _buildBalance(tradingState),

              const SizedBox(height: 16),

              if (tradingState.errorMessage != null)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.negative.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    tradingState.errorMessage!,
                    style: const TextStyle(color: AppTheme.negative),
                  ),
                ),

              const SizedBox(height: 20),

              SizedBox(
                height: 52,
                child: FilledButton(
                  onPressed:
                      tradingState.isLoading ||
                          tradingState.isSubmitting ||
                          _quantity <= 0
                      ? null
                      : _submitOrder,
                  child: tradingState.isSubmitting
                      ? const CircularProgressIndicator()
                      : Text(
                          _side == OrderSide.buy
                              ? 'Place Buy Order'
                              : 'Place Sell Order',
                        ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildLivePrice() {
    return BlocSelector<MarketCubit, MarketState, int?>(
      selector: (state) => state.quotes[widget.symbol]?.ltpPaise,
      builder: (context, price) {
        if (price == null) {
          return const Text('Loading market price...');
        }

        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.surface,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'LAST TRADED PRICE',
                style: TextStyle(color: AppTheme.secondaryText, fontSize: 11),
              ),
              const SizedBox(height: 8),
              Text(
                MoneyUtils.formatPaise(price),
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 5),
              const Text(
                'Live market price',
                style: TextStyle(color: AppTheme.positive, fontSize: 11),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildOrderSummary() {
    return BlocSelector<MarketCubit, MarketState, int?>(
      selector: (state) => state.quotes[widget.symbol]?.ltpPaise,
      builder: (context, price) {
        final total = (price ?? 0) * _quantity;

        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.surface,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              _summaryRow('Quantity', _quantity.toString()),
              const SizedBox(height: 12),
              _summaryRow('Estimated LTP', MoneyUtils.formatPaise(price ?? 0)),
              const Divider(height: 24),
              _summaryRow(
                'Estimated Order Value',
                MoneyUtils.formatPaise(total),
                bold: true,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBalance(TradingState state) {
    return _summaryRow(
      'Available Balance',
      MoneyUtils.formatPaise(state.walletBalancePaise),
    );
  }

  Widget _summaryRow(String title, String value, {bool bold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: const TextStyle(color: AppTheme.secondaryText)),
        Text(
          value,
          style: TextStyle(
            fontWeight: bold ? FontWeight.bold : FontWeight.normal,
            fontSize: bold ? 16 : 14,
          ),
        ),
      ],
    );
  }

  Future<void> _submitOrder() async {
    final success = await context.read<TradingCubit>().placeOrder(
      symbol: widget.symbol,
      side: _side,
      quantity: _quantity,
    );

    if (!mounted || !success) return;

    final order = context.read<TradingCubit>().state.lastExecutedOrder;

    if (order == null) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => OrderConfirmationScreen(order: order)),
    );
  }
}
