import 'package:trade_app_task/features/watchlist/domain/entities/watchlist.dart';

abstract class WatchlistRepository {
  List<Watchlist> getWatchlists();

  Future<void> saveWatchlists(List<Watchlist> watchlists);

  String? getSelectedId();

  Future<void> saveSelectedId(String? id);
}
