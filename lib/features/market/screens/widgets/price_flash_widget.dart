import 'package:flutter/material.dart';

import '../../../../../app/theme/app_theme.dart';
import '../../../../../core/models/stock.dart';
import '../../../../../core/utils/money_utils.dart';

class PriceFlashWidget extends StatefulWidget {
  final StockQuote quote;

  const PriceFlashWidget({super.key, required this.quote});

  @override
  State<PriceFlashWidget> createState() => _PriceFlashWidgetState();
}

class _PriceFlashWidgetState extends State<PriceFlashWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  Color _flashColor = Colors.transparent;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );
  }

  @override
  void didUpdateWidget(covariant PriceFlashWidget oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.quote.ltpPaise != widget.quote.ltpPaise) {
      if (widget.quote.isPriceUp) {
        _flashColor = AppTheme.positive;
      } else if (widget.quote.isPriceDown) {
        _flashColor = AppTheme.negative;
      }

      _controller.forward(from: 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
          decoration: BoxDecoration(
            color: _flashColor.withValues(
              alpha: (1 - _controller.value) * 0.25,
            ),
            borderRadius: BorderRadius.circular(6),
          ),
          child: child,
        );
      },
      child: Text(
        MoneyUtils.formatPaise(widget.quote.ltpPaise),
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}
