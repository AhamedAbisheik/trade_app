import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trade_app/features/trading/screens/trading_ticket_screen.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/constants/app_constants.dart';
import '../bloc/watchlist_cubit.dart';
import '../bloc/watchlist_state.dart';
import '../models/watchlist.dart';
import 'widgets/watchlist_stock_row.dart';

class WatchlistScreen extends StatelessWidget {
  const WatchlistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<WatchlistCubit, WatchlistState>(
      builder: (context, state) {
        if (state.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state.errorMessage != null) {
          return Center(child: Text(state.errorMessage!));
        }

        final selected = state.selectedWatchlist;

        return Scaffold(
          appBar: AppBar(
            title: const Text(
              'My Watchlists',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            actions: [
              IconButton(
                tooltip: 'Create watchlist',
                onPressed: () => _showNameDialog(context),
                icon: const Icon(Icons.add),
              ),
            ],
          ),
          body: Column(
            children: [
              _buildWatchlistSelector(context, state),
              if (selected != null) _buildActionBar(context, selected),
              Expanded(
                child: selected == null
                    ? const Center(child: Text('Create your first watchlist'))
                    : _buildStockList(context, selected),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildWatchlistSelector(BuildContext context, WatchlistState state) {
    return SizedBox(
      height: 54,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        scrollDirection: Axis.horizontal,
        itemCount: state.watchlists.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final watchlist = state.watchlists[index];

          final selected = watchlist.id == state.selectedWatchlistId;

          return ChoiceChip(
            label: Text(watchlist.name),
            selected: selected,
            onSelected: (_) {
              context.read<WatchlistCubit>().selectWatchlist(watchlist.id);
            },
          );
        },
      ),
    );
  }

  Widget _buildActionBar(BuildContext context, Watchlist watchlist) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              '${watchlist.stockSymbols.length} stocks',
              style: const TextStyle(color: AppTheme.secondaryText),
            ),
          ),
          IconButton(
            tooltip: 'Rename',
            onPressed: () => _showNameDialog(
              context,
              existingName: watchlist.name,
              onSave: (name) {
                context.read<WatchlistCubit>().renameWatchlist(
                  watchlist.id,
                  name,
                );
              },
            ),
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.red),
            tooltip: 'Delete watchlist',
            onPressed: () {
              _showDeleteConfirmation(context, watchlist);
            },
          ),
          IconButton(
            tooltip: 'Add stock',
            onPressed: () => _showStockPicker(context),
            icon: const Icon(Icons.add_circle_outline),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context, Watchlist watchlist) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Watchlist'),
          content: Text('Are you sure you want to delete "${watchlist.name}"?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.pop(dialogContext);

                await context.read<WatchlistCubit>().deleteWatchlist(
                  watchlist.id,
                );
              },
              child: const Text('Delete', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }

  Widget _buildStockList(BuildContext context, Watchlist watchlist) {
    if (watchlist.stockSymbols.isEmpty) {
      return const Center(
        child: Text('Your watchlist is empty. Add stocks to begin.'),
      );
    }

    return ReorderableListView.builder(
      padding: const EdgeInsets.only(bottom: 20),
      itemCount: watchlist.stockSymbols.length,
      onReorder: (oldIndex, newIndex) {
        context.read<WatchlistCubit>().reorderStocks(oldIndex, newIndex);
      },
      itemBuilder: (context, index) {
        final symbol = watchlist.stockSymbols[index];

        final stock = AppConstants.stocks.firstWhere(
          (item) => item.symbol == symbol,
        );

        return ReorderableDelayedDragStartListener(
          key: ValueKey('${watchlist.id}_$symbol'),
          index: index,
          child: WatchlistStockRow(
            stock: stock,
            onRemove: () {
              context.read<WatchlistCubit>().removeStock(symbol);
            },
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => TradingTicketScreen(symbol: symbol),
                ),
              );
            },
          ),
        );
      },
    );
  }

  void _showNameDialog(
    BuildContext context, {
    String? existingName,
    ValueChanged<String>? onSave,
  }) {
    final controller = TextEditingController(text: existingName ?? '');

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(
            existingName == null ? 'Create Watchlist' : 'Rename Watchlist',
          ),
          content: TextField(
            controller: controller,
            autofocus: true,
            maxLength: 30,
            decoration: const InputDecoration(hintText: 'Enter watchlist name'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                final name = controller.text.trim();

                if (name.isEmpty) return;

                if (onSave != null) {
                  onSave(name);
                } else {
                  context.read<WatchlistCubit>().createWatchlist(name);
                }

                Navigator.pop(dialogContext);
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  // void _confirmDelete(BuildContext context, Watchlist watchlist) {
  //   if (context.read<WatchlistCubit>().state.watchlists.length <= 1) {
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       const SnackBar(content: Text('At least one watchlist is required.')),
  //     );
  //     return;
  //   }

  //   showDialog(
  //     context: context,
  //     builder: (dialogContext) {
  //       return AlertDialog(
  //         title: const Text('Delete Watchlist?'),
  //         content: Text('Delete "${watchlist.name}" and its saved stock list?'),
  //         actions: [
  //           TextButton(
  //             onPressed: () => Navigator.pop(dialogContext),
  //             child: const Text('Cancel'),
  //           ),
  //           FilledButton(
  //             onPressed: () {
  //               context.read<WatchlistCubit>().deleteWatchlist(watchlist.id);

  //               Navigator.pop(dialogContext);
  //             },
  //             child: const Text('Delete'),
  //           ),
  //         ],
  //       );
  //     },
  //   );
  // }

  void _showStockPicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        final current = context.read<WatchlistCubit>().state.selectedWatchlist;

        final existing = current?.stockSymbols.toSet() ?? {};

        return SafeArea(
          child: SizedBox(
            height: MediaQuery.sizeOf(sheetContext).height * 0.7,
            child: Column(
              children: [
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    'Add Stocks',
                    style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    itemCount: AppConstants.stocks.length,
                    itemBuilder: (context, index) {
                      final stock = AppConstants.stocks[index];

                      final alreadyAdded = existing.contains(stock.symbol);

                      return ListTile(
                        title: Text(stock.symbol),
                        subtitle: Text(stock.companyName),
                        trailing: alreadyAdded
                            ? const Icon(
                                Icons.check_circle,
                                color: AppTheme.positive,
                              )
                            : const Icon(Icons.add),
                        onTap: alreadyAdded
                            ? null
                            : () {
                                context.read<WatchlistCubit>().addStock(
                                  stock.symbol,
                                );

                                Navigator.pop(sheetContext);
                              },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
