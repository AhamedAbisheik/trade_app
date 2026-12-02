import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/utils/money_utils.dart';
import '../../bloc/holdings_cubit.dart';
import '../../bloc/holdings_state.dart';

class PortfolioSummary extends StatelessWidget {
  const PortfolioSummary({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocSelector<
      HoldingsCubit,
      HoldingsState,
      ({int invested, int current, int pnl, double percent})
    >(
      selector: (state) => (
        invested: state.totalInvestedPaise,
        current: state.totalCurrentValuePaise,
        pnl: state.totalProfitLossPaise,
        percent: state.totalProfitLossPercent,
      ),
      builder: (context, summary) {
        final isPositive = summary.pnl >= 0;

        final pnlColor = summary.pnl == 0
            ? AppTheme.secondaryText
            : isPositive
            ? AppTheme.positive
            : AppTheme.negative;

        return Container(
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppTheme.surface,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'PORTFOLIO SUMMARY',
                style: TextStyle(
                  color: AppTheme.secondaryText,
                  fontSize: 11,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                MoneyUtils.formatPaise(summary.current),
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Text(
                'Current Portfolio Value',
                style: TextStyle(color: AppTheme.secondaryText, fontSize: 12),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: _summaryItem(
                      'Invested',
                      MoneyUtils.formatPaise(summary.invested),
                    ),
                  ),
                  Expanded(
                    child: _summaryItem(
                      'Total P&L',
                      '${summary.pnl >= 0 ? '+' : ''}${MoneyUtils.formatPaise(summary.pnl)}',
                      valueColor: pnlColor,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Text(
                    'Overall Return',
                    style: TextStyle(
                      color: AppTheme.secondaryText,
                      fontSize: 12,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '${summary.percent >= 0 ? '+' : ''}${summary.percent.toStringAsFixed(2)}%',
                    style: TextStyle(
                      color: pnlColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _summaryItem(String title, String value, {Color? valueColor}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(color: AppTheme.secondaryText, fontSize: 12),
        ),
        const SizedBox(height: 6),
        Text(
          value,
          style: TextStyle(
            color: valueColor,
            fontWeight: FontWeight.bold,
            fontSize: 15,
          ),
        ),
      ],
    );
  }
}
