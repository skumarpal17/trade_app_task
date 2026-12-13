class Watchlist {
  Watchlist({
    required this.id,
    required this.name,
    List<String> symbols = const [],
  }) : symbols = List.unmodifiable(symbols);

  final String id;
  final String name;
  final List<String> symbols;

  bool contains(String symbol) => symbols.contains(symbol);

  Watchlist rename(String newName) => _copy(name: newName.trim());

  Watchlist toggle(String symbol) =>
      contains(symbol) ? remove(symbol) : _copy(symbols: [...symbols, symbol]);

  Watchlist remove(String symbol) =>
      _copy(symbols: [...symbols]..remove(symbol));

  Watchlist insertAt(int index, String symbol) {
    if (contains(symbol)) return this;
    return _copy(
      symbols: [...symbols]..insert(index.clamp(0, symbols.length), symbol),
    );
  }

  Watchlist move(int from, int to) {
    final reordered = [...symbols];
    final symbol = reordered.removeAt(from);
    reordered.insert(to.clamp(0, reordered.length), symbol);
    return _copy(symbols: reordered);
  }

  Watchlist _copy({String? name, List<String>? symbols}) => Watchlist(
        id: id,
        name: name ?? this.name,
        symbols: symbols ?? this.symbols,
      );
}
