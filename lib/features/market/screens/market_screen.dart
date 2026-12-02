import 'package:flutter/material.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/constants/app_constants.dart';
import 'widgets/stock_row.dart';

class MarketScreen extends StatelessWidget {
  const MarketScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '021 Trading',
              style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
            ),
            Text(
              'MARKET OVERVIEW',
              style: TextStyle(
                color: AppTheme.secondaryText,
                fontSize: 10,
                letterSpacing: 1.5,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.notifications_outlined),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          _buildMarketHeader(),
          Expanded(
            child: ListView.builder(
              itemCount: AppConstants.stocks.length,
              itemBuilder: (context, index) {
                final stock = AppConstants.stocks[index];

                return StockRow(key: ValueKey(stock.symbol), stock: stock);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMarketHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      color: AppTheme.surface,
      child: const Row(
        children: [
          Expanded(
            flex: 4,
            child: Text(
              'STOCK',
              style: TextStyle(
                color: AppTheme.secondaryText,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              'LTP',
              style: TextStyle(
                color: AppTheme.secondaryText,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              'CHANGE',
              textAlign: TextAlign.end,
              style: TextStyle(
                color: AppTheme.secondaryText,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
