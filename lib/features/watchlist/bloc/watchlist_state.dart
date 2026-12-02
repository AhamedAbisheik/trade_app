import 'package:equatable/equatable.dart';

import '../models/watchlist.dart';

class WatchlistState extends Equatable {
  final List<Watchlist> watchlists;
  final String? selectedWatchlistId;
  final bool isLoading;
  final String? errorMessage;

  const WatchlistState({
    this.watchlists = const [],
    this.selectedWatchlistId,
    this.isLoading = false,
    this.errorMessage,
  });

  Watchlist? get selectedWatchlist {
    for (final watchlist in watchlists) {
      if (watchlist.id == selectedWatchlistId) {
        return watchlist;
      }
    }

    return null;
  }

  WatchlistState copyWith({
    List<Watchlist>? watchlists,
    String? selectedWatchlistId,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) {
    return WatchlistState(
      watchlists: watchlists ?? this.watchlists,
      selectedWatchlistId: selectedWatchlistId ?? this.selectedWatchlistId,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    watchlists,
    selectedWatchlistId,
    isLoading,
    errorMessage,
  ];
}
