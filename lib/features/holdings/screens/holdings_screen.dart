import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../app/theme/app_theme.dart';
import '../../market/bloc/market_cubit.dart';
import '../../trading/bloc/trading_cubit.dart';
import '../bloc/holdings_cubit.dart';
import '../bloc/holdings_state.dart';
import 'widgets/holding_row.dart';
import 'widgets/portfolio_summary.dart';

class HoldingsScreen extends StatelessWidget {
  const HoldingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => HoldingsCubit(
        context.read<TradingCubit>(),
        context.read<MarketCubit>(),
      ),
      child: const _HoldingsView(),
    );
  }
}

class _HoldingsView extends StatelessWidget {
  const _HoldingsView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'My Portfolio',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            onPressed: () {
              context.read<HoldingsCubit>().refresh();
            },
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: BlocBuilder<HoldingsCubit, HoldingsState>(
        buildWhen: (previous, current) =>
            previous.holdings.isEmpty != current.holdings.isEmpty,
        builder: (context, state) {
          if (state.holdings.isEmpty) {
            return _emptyState();
          }

          return Column(
            children: [
              const PortfolioSummary(),
              _buildSortOptions(context),
              const SizedBox(height: 8),
              _buildListHeader(),
              Expanded(
                child: BlocSelector<HoldingsCubit, HoldingsState, List<String>>(
                  selector: (state) =>
                      state.holdings.map((item) => item.stock.symbol).toList(),
                  builder: (context, symbols) {
                    return ListView.builder(
                      itemCount: symbols.length,
                      itemBuilder: (context, index) {
                        final symbol = symbols[index];

                        return HoldingRow(
                          key: ValueKey(symbol),
                          symbol: symbol,
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSortOptions(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          const Expanded(
            child: Text(
              'Your Investments',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
            ),
          ),
          BlocSelector<HoldingsCubit, HoldingsState, HoldingsSortType>(
            selector: (state) => state.sortType,
            builder: (context, sortType) {
              return DropdownButton<HoldingsSortType>(
                value: sortType,
                underline: const SizedBox.shrink(),
                dropdownColor: AppTheme.surface,
                items: const [
                  DropdownMenuItem(
                    value: HoldingsSortType.profitLoss,
                    child: Text('P&L'),
                  ),
                  DropdownMenuItem(
                    value: HoldingsSortType.symbol,
                    child: Text('Symbol'),
                  ),
                  DropdownMenuItem(
                    value: HoldingsSortType.currentValue,
                    child: Text('Value'),
                  ),
                ],
                onChanged: (value) {
                  if (value != null) {
                    context.read<HoldingsCubit>().changeSort(value);
                  }
                },
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildListHeader() {
    return Container(
      color: AppTheme.surface,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: const Row(
        children: [
          Expanded(
            child: Text(
              'STOCK / QTY',
              style: TextStyle(color: AppTheme.secondaryText, fontSize: 10),
            ),
          ),
          Text(
            'VALUE / P&L',
            style: TextStyle(color: AppTheme.secondaryText, fontSize: 10),
          ),
        ],
      ),
    );
  }

  Widget _emptyState() {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.account_balance_wallet_outlined,
            size: 56,
            color: AppTheme.secondaryText,
          ),
          SizedBox(height: 16),
          Text(
            'No Holdings Yet',
            style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 8),
          Text(
            'Your purchased stocks will appear here.',
            style: TextStyle(color: AppTheme.secondaryText),
          ),
        ],
      ),
    );
  }
}
