import 'package:flutter_bloc/flutter_bloc.dart';

import '../models/watchlist.dart';
import '../repository/watchlist_repository.dart';
import 'watchlist_state.dart';

class WatchlistCubit extends Cubit<WatchlistState> {
  final WatchlistRepository _repository;

  WatchlistCubit(this._repository)
    : super(const WatchlistState(isLoading: true));

  Future<void> initialize() async {
    try {
      final watchlists = await _repository.loadWatchlists();

      if (isClosed) return;

      emit(
        state.copyWith(
          watchlists: watchlists,
          selectedWatchlistId: watchlists.isEmpty ? null : watchlists.first.id,
          isLoading: false,
          clearError: true,
        ),
      );
    } catch (error) {
      if (isClosed) return;

      emit(state.copyWith(isLoading: false, errorMessage: error.toString()));
    }
  }
Future<void> _saveAndEmit(
  List<Watchlist> watchlists, {
  String? selectedId,
}) async {
  await _repository.saveWatchlists(watchlists);

  emit(state.copyWith(
    watchlists: watchlists,
    selectedWatchlistId: selectedId ?? state.selectedWatchlistId,
    errorMessage: null,
  ));
}

  Future<void> createWatchlist(String name) async {
    final trimmedName = name.trim();

    if (trimmedName.isEmpty) return;

    final watchlist = Watchlist(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: trimmedName,
      stockSymbols: const [],
    );

    final updated = [...state.watchlists, watchlist];

    await _saveAndEmit(updated, selectedId: watchlist.id);
  }

  Future<void> renameWatchlist(String id, String newName) async {
    final trimmedName = newName.trim();

    if (trimmedName.isEmpty) return;

    final updated = state.watchlists.map((watchlist) {
      if (watchlist.id != id) return watchlist;

      return watchlist.copyWith(name: trimmedName);
    }).toList();

    await _saveAndEmit(updated);
  }
Future<void> deleteWatchlist(String watchlistId) async {
  final currentWatchlists = state.watchlists;

  if (currentWatchlists.length <= 1) {
    emit(state.copyWith(
      errorMessage: 'At least one watchlist must remain.',
    ));
    return;
  }

  final updatedWatchlists = currentWatchlists
      .where((watchlist) => watchlist.id != watchlistId)
      .toList();

  if (updatedWatchlists.length == currentWatchlists.length) {
    return;
  }

  final selectedId = state.selectedWatchlistId == watchlistId
      ? updatedWatchlists.first.id
      : state.selectedWatchlistId;

  await _saveAndEmit(
    updatedWatchlists,
    selectedId: selectedId,
  );
}
  // Future<void> deleteWatchlist(String id) async {
  //   if (state.watchlists.length <= 1) return;

  //   final updated = state.watchlists
  //       .where((watchlist) => watchlist.id != id)
  //       .toList();

  //   final nextSelectedId = state.selectedWatchlistId == id
  //       ? updated.first.id
  //       : state.selectedWatchlistId;

  //   await _saveAndEmit(updated, selectedId: nextSelectedId);
  // }

  void selectWatchlist(String id) {
    if (!state.watchlists.any((item) => item.id == id)) {
      return;
    }

    emit(state.copyWith(selectedWatchlistId: id, clearError: true));
  }

  Future<void> addStock(String symbol) async {
    final current = state.selectedWatchlist;

    if (current == null || current.stockSymbols.contains(symbol)) {
      return;
    }

    final updated = state.watchlists.map((watchlist) {
      if (watchlist.id != current.id) return watchlist;

      return watchlist.copyWith(
        stockSymbols: [...watchlist.stockSymbols, symbol],
      );
    }).toList();

    await _saveAndEmit(updated);
  }

  Future<void> removeStock(String symbol) async {
    final current = state.selectedWatchlist;

    if (current == null) return;

    final updated = state.watchlists.map((watchlist) {
      if (watchlist.id != current.id) return watchlist;

      return watchlist.copyWith(
        stockSymbols: watchlist.stockSymbols
            .where((item) => item != symbol)
            .toList(),
      );
    }).toList();

    await _saveAndEmit(updated);
  }

  Future<void> reorderStocks(int oldIndex, int newIndex) async {
    final current = state.selectedWatchlist;

    if (current == null) return;

    final symbols = [...current.stockSymbols];

    if (oldIndex < 0 || oldIndex >= symbols.length) return;

    if (newIndex > oldIndex) {
      newIndex--;
    }

    if (newIndex < 0 || newIndex >= symbols.length) return;

    final item = symbols.removeAt(oldIndex);
    symbols.insert(newIndex, item);

    final updated = state.watchlists.map((watchlist) {
      if (watchlist.id != current.id) return watchlist;

      return watchlist.copyWith(stockSymbols: symbols);
    }).toList();

    await _saveAndEmit(updated);
  }
}
