import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/models/stock.dart';
import '../../../../core/utils/money_utils.dart';
import '../../bloc/market_cubit.dart';
import '../../bloc/market_state.dart';
import 'price_flash_widget.dart';

class StockRow extends StatelessWidget {
  final Stock stock;

  const StockRow({super.key, required this.stock});

  @override
  Widget build(BuildContext context) {
    return BlocSelector<MarketCubit, MarketState, StockQuote?>(
      selector: (state) => state.quotes[stock.symbol],
      builder: (context, quote) {
        if (quote == null) {
          return const SizedBox.shrink();
        }

        final change = quote.changePaise;
        final isPositive = change >= 0;

        final changeColor = change == 0
            ? AppTheme.secondaryText
            : isPositive
            ? AppTheme.positive
            : AppTheme.negative;

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
          decoration: const BoxDecoration(
            border: Border(
              bottom: BorderSide(color: Color(0xFF263247), width: 0.6),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                flex: 4,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      stock.symbol,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      stock.companyName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppTheme.secondaryText,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(flex: 3, child: PriceFlashWidget(quote: quote)),
              Expanded(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${isPositive ? '+' : ''}${MoneyUtils.formatPaise(change)}',
                      style: TextStyle(
                        color: changeColor,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${isPositive ? '+' : ''}${quote.changePercent.toStringAsFixed(2)}%',
                      style: TextStyle(color: changeColor, fontSize: 11),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
