import 'package:trade_app_task/features/watchlist/domain/entities/watchlist.dart';
import 'package:trade_app_task/features/watchlist/domain/repositories/watchlist_repository.dart';

class SaveWatchlists {
  const SaveWatchlists(this._repository);

  final WatchlistRepository _repository;

  Future<void> call(List<Watchlist> watchlists) =>
      _repository.saveWatchlists(watchlists);
}
