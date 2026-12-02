import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/models/stock.dart';
import '../../../../core/utils/money_utils.dart';
import '../../../market/bloc/market_cubit.dart';
import '../../../market/bloc/market_state.dart';
import '../../../market/screens/widgets/price_flash_widget.dart';

class WatchlistStockRow extends StatelessWidget {
  final Stock stock;
  final VoidCallback onRemove;
  final VoidCallback onTap;

  const WatchlistStockRow({
    super.key,
    required this.stock,
    required this.onRemove,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return BlocSelector<MarketCubit, MarketState, StockQuote?>(
      selector: (state) => state.quotes[stock.symbol],
      builder: (context, quote) {
        if (quote == null) {
          return const SizedBox.shrink();
        }

        final change = quote.changePaise;

        final color = change > 0
            ? AppTheme.positive
            : change < 0
            ? AppTheme.negative
            : AppTheme.secondaryText;

        return Material(
          color: AppTheme.background,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
              child: Row(
                children: [
                  const Icon(
                    Icons.drag_indicator,
                    color: AppTheme.secondaryText,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 4,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          stock.symbol,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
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
                          MoneyUtils.formatPaise(change),
                          style: TextStyle(
                            color: color,
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${quote.changePercent.toStringAsFixed(2)}%',
                          style: TextStyle(color: color, fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                  PopupMenuButton<String>(
                    onSelected: (value) {
                      if (value == 'remove') onRemove();
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(
                        value: 'remove',
                        child: Text('Remove stock'),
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
}
