import 'dart:convert';

import 'package:hive/hive.dart';

import '../models/watchlist.dart';

class WatchlistRepository {
  final Box<String> _box;

  static const String _storageKey = 'watchlists';

  WatchlistRepository(this._box);

  Future<List<Watchlist>> loadWatchlists() async {
    final jsonString = _box.get(_storageKey);

    if (jsonString == null || jsonString.isEmpty) {
      final defaults = [
        const Watchlist(
          id: 'default_watchlist',
          name: 'My Watchlist',
          stockSymbols: ['RELIANCE', 'TCS', 'INFY'],
        ),
      ];

      await saveWatchlists(defaults);

      return defaults;
    }

    try {
      final decoded = jsonDecode(jsonString) as List;

      return decoded.map((item) {
        final map = Map<String, dynamic>.from(item);

        return Watchlist(
          id: map['id'] as String,
          name: map['name'] as String,
          stockSymbols: List<String>.from(map['stockSymbols'] as List),
        );
      }).toList();
    } catch (_) {
      throw const FormatException('Unable to load saved watchlists.');
    }
  }

  Future<void> saveWatchlists(List<Watchlist> watchlists) async {
    final data = watchlists.map((watchlist) {
      return {
        'id': watchlist.id,
        'name': watchlist.name,
        'stockSymbols': watchlist.stockSymbols,
      };
    }).toList();

    await _box.put(_storageKey, jsonEncode(data));
  }
}
