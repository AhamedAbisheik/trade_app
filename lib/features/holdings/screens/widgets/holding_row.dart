import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/utils/money_utils.dart';
import '../../../trading/screens/trading_ticket_screen.dart';
import '../../bloc/holdings_cubit.dart';
import '../../bloc/holdings_state.dart';
import '../../models/holding_view_data.dart';

class HoldingRow extends StatelessWidget {
  final String symbol;

  const HoldingRow({super.key, required this.symbol});

  @override
  Widget build(BuildContext context) {
    return BlocSelector<HoldingsCubit, HoldingsState, HoldingViewData?>(
      selector: (state) {
        for (final item in state.holdings) {
          if (item.stock.symbol == symbol) return item;
        }

        return null;
      },
      builder: (context, item) {
        if (item == null) {
          return const SizedBox.shrink();
        }

        final pnl = item.profitLossPaise;

        final pnlColor = pnl > 0
            ? AppTheme.positive
            : pnl < 0
            ? AppTheme.negative
            : AppTheme.secondaryText;

        return Material(
          color: AppTheme.background,
          child: InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => TradingTicketScreen(symbol: symbol),
                ),
              );
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.stock.symbol,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Qty: ${item.holding.quantity}',
                              style: const TextStyle(
                                color: AppTheme.secondaryText,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            MoneyUtils.formatPaise(item.currentValuePaise),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${pnl >= 0 ? '+' : ''}${MoneyUtils.formatPaise(pnl)}',
                            style: TextStyle(
                              color: pnlColor,
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _detail(
                        'AVG COST',
                        MoneyUtils.formatPaise(item.holding.averagePricePaise),
                      ),
                      const Spacer(),
                      _detail(
                        'LTP',
                        MoneyUtils.formatPaise(item.quote.ltpPaise),
                      ),
                      const Spacer(),
                      _detail(
                        'RETURN',
                        '${item.profitLossPercent.toStringAsFixed(2)}%',
                        valueColor: pnlColor,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _detail(String title, String value, {Color? valueColor}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: AppTheme.secondaryText,
            fontSize: 9,
            letterSpacing: 0.6,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            color: valueColor,
            fontWeight: FontWeight.w600,
            fontSize: 11,
          ),
        ),
      ],
    );
  }
}
