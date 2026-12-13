import 'package:trade_app_task/features/watchlist/domain/entities/watchlist.dart';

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
