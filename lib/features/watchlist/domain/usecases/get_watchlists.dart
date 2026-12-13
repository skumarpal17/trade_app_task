import 'package:trade_app_task/features/watchlist/domain/entities/watchlist.dart';
import 'package:trade_app_task/features/watchlist/domain/repositories/watchlist_repository.dart';

class GetWatchlists {
  const GetWatchlists(this._repository);

  final WatchlistRepository _repository;

  List<Watchlist> call() => _repository.getWatchlists();
}
