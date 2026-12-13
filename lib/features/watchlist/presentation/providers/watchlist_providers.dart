import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trade_app_task/core/storage/shared_prefs_provider.dart';
import 'package:trade_app_task/features/watchlist/data/datasources/watchlist_local_datasource.dart';
import 'package:trade_app_task/features/watchlist/data/repositories/watchlist_repository_impl.dart';
import 'package:trade_app_task/features/watchlist/domain/entities/watchlist.dart';
import 'package:trade_app_task/features/watchlist/domain/repositories/watchlist_repository.dart';

final watchlistLocalDataSourceProvider = Provider(
  (ref) => WatchlistLocalDataSource(ref.watch(sharedPreferencesProvider)),
);

final watchlistRepositoryProvider = Provider<WatchlistRepository>(
  (ref) => WatchlistRepositoryImpl(ref.watch(watchlistLocalDataSourceProvider)),
);

class WatchlistState {
  const WatchlistState({required this.watchlists, this.selectedId});

  final List<Watchlist> watchlists;
  final String? selectedId;

  Watchlist? byId(String id) {
    for (final watchlist in watchlists) {
      if (watchlist.id == id) return watchlist;
    }
    return null;
  }

  Watchlist? get selected {
    final id = selectedId;
    final match = id == null ? null : byId(id);
    return match ?? (watchlists.isEmpty ? null : watchlists.first);
  }
}

final watchlistProvider = NotifierProvider<WatchlistNotifier, WatchlistState>(
  WatchlistNotifier.new,
);

class WatchlistNotifier extends Notifier<WatchlistState> {
  WatchlistRepository get _repository => ref.read(watchlistRepositoryProvider);

  @override
  WatchlistState build() {
    final repository = ref.watch(watchlistRepositoryProvider);
    var watchlists = repository.getWatchlists();

    if (watchlists.isEmpty) {
      watchlists = [
        Watchlist(
          id: _newId(),
          name: 'My Watchlist',
          symbols: const ['RELIANCE', 'TCS', 'INFY'],
        ),
      ];
      unawaited(repository.saveWatchlists(watchlists));
    }

    return WatchlistState(
      watchlists: watchlists,
      selectedId: repository.getSelectedId(),
    );
  }

  // ---------- Watchlist CRUD ----------

  void create(String name) {
    final watchlist = Watchlist(id: _newId(), name: name.trim());
    _save([...state.watchlists, watchlist], selectedId: watchlist.id);
  }

  void rename(String id, String name) {
    _updateWatchlist(id, (w) => w.copyWith(name: name.trim()));
  }

  void delete(String id) {
    final index = state.watchlists.indexWhere((w) => w.id == id);
    if (index == -1) return;

    final remaining = [...state.watchlists]..removeAt(index);

    // Selected list delete hui toh uske padosi ko select karo.
    var selectedId = state.selected?.id;
    if (selectedId == id) {
      selectedId = remaining.isEmpty
          ? null
          : remaining[min(index, remaining.length - 1)].id;
    }

    _save(remaining, selectedId: selectedId);
  }

  void select(String id) {
    if (state.selectedId == id) return;
    _save(state.watchlists, selectedId: id);
  }

  // ---------- Stocks inside a watchlist ----------

  /// Picker se: agar list me hai toh hata do, warna end me jod do.
  void toggleSymbol(String watchlistId, String symbol) {
    _updateWatchlist(watchlistId, (w) {
      final symbols = [...w.symbols];
      if (symbols.contains(symbol)) {
        symbols.remove(symbol);
      } else {
        symbols.add(symbol);
      }
      return w.copyWith(symbols: symbols);
    });
  }

  void removeSymbol(String watchlistId, String symbol) {
    _updateWatchlist(
      watchlistId,
      (w) => w.copyWith(symbols: [...w.symbols]..remove(symbol)),
    );
  }

  /// Undo ke liye — symbol ko purani position par wapas daalta hai.
  void insertSymbol(String watchlistId, String symbol, int index) {
    _updateWatchlist(watchlistId, (w) {
      if (w.contains(symbol)) return w;
      final symbols = [...w.symbols];
      symbols.insert(index.clamp(0, symbols.length), symbol);
      return w.copyWith(symbols: symbols);
    });
  }

  void reorder(String watchlistId, int oldIndex, int newIndex) {
    _updateWatchlist(watchlistId, (w) {
      final symbols = [...w.symbols];
      // ReorderableListView ka newIndex "item hatne se pehle" ka hota hai.
      final target = newIndex > oldIndex ? newIndex - 1 : newIndex;
      final symbol = symbols.removeAt(oldIndex);
      symbols.insert(target, symbol);
      return w.copyWith(symbols: symbols);
    });
  }

  // ---------- Helpers ----------

  void _updateWatchlist(String id, Watchlist Function(Watchlist) update) {
    final watchlists = [
      for (final w in state.watchlists) w.id == id ? update(w) : w,
    ];
    _save(watchlists, selectedId: state.selectedId);
  }

  /// State turant update (UI sync), disk par write background me.
  void _save(List<Watchlist> watchlists, {required String? selectedId}) {
    state = WatchlistState(watchlists: watchlists, selectedId: selectedId);
    unawaited(_repository.saveWatchlists(watchlists));
    unawaited(_repository.saveSelectedId(selectedId));
  }

  static String _newId() => DateTime.now().microsecondsSinceEpoch.toString();
}
