import 'package:equatable/equatable.dart';

class Watchlist extends Equatable {
  final String id;
  final String name;
  final List<String> stockSymbols;

  const Watchlist({
    required this.id,
    required this.name,
    required this.stockSymbols,
  });

  Watchlist copyWith({String? name, List<String>? stockSymbols}) {
    return Watchlist(
      id: id,
      name: name ?? this.name,
      stockSymbols: stockSymbols ?? this.stockSymbols,
    );
  }

  @override
  List<Object?> get props => [id, name, stockSymbols];
}
