import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trade_app_task/features/watchlist/domain/entities/watchlist.dart';
import 'package:trade_app_task/features/watchlist/presentation/providers/watchlist_state.dart';
import 'package:trade_app_task/features/watchlist/watchlist_injection.dart';

export 'package:trade_app_task/features/watchlist/presentation/providers/watchlist_state.dart';

final watchlistProvider = NotifierProvider<WatchlistNotifier, WatchlistState>(
  WatchlistNotifier.new,
);

class WatchlistNotifier extends Notifier<WatchlistState> {
  static const _defaultName = 'My Watchlist';
  static const _defaultSymbols = ['RELIANCE', 'TCS', 'INFY'];

  @override
  WatchlistState build() {
    var watchlists = ref.watch(getWatchlistsProvider)();

    if (watchlists.isEmpty) {
      watchlists = [
        Watchlist(id: _newId(), name: _defaultName, symbols: _defaultSymbols),
      ];
      unawaited(ref.read(saveWatchlistsProvider)(watchlists));
    }

    return WatchlistState(
      watchlists: watchlists,
      selectedId: ref.watch(getSelectedWatchlistIdProvider)(),
    );
  }

  void create(String name) {
    final watchlist = Watchlist(id: _newId(), name: name.trim());
    _save([...state.watchlists, watchlist], selectedId: watchlist.id);
  }

  void rename(String id, String name) => _update(id, (w) => w.rename(name));

  void delete(String id) {
    final index = state.watchlists.indexWhere((w) => w.id == id);
    if (index == -1) return;

    final remaining = [...state.watchlists]..removeAt(index);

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

  void toggleSymbol(String watchlistId, String symbol) =>
      _update(watchlistId, (w) => w.toggle(symbol));

  void removeSymbol(String watchlistId, String symbol) =>
      _update(watchlistId, (w) => w.remove(symbol));

  void insertSymbol(String watchlistId, String symbol, int index) =>
      _update(watchlistId, (w) => w.insertAt(index, symbol));

  /// [newIndex] follows ReorderableListView semantics (index before removal).
  void reorder(String watchlistId, int oldIndex, int newIndex) {
    final target = newIndex > oldIndex ? newIndex - 1 : newIndex;
    _update(watchlistId, (w) => w.move(oldIndex, target));
  }

  void _update(String id, Watchlist Function(Watchlist) change) {
    final watchlists = [
      for (final w in state.watchlists) w.id == id ? change(w) : w,
    ];
    _save(watchlists, selectedId: state.selectedId);
  }

  void _save(List<Watchlist> watchlists, {required String? selectedId}) {
    state = WatchlistState(watchlists: watchlists, selectedId: selectedId);
    unawaited(ref.read(saveWatchlistsProvider)(watchlists));
    unawaited(ref.read(saveSelectedWatchlistIdProvider)(selectedId));
  }

  static String _newId() => DateTime.now().microsecondsSinceEpoch.toString();
}
