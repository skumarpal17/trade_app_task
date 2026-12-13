import 'package:trade_app_task/features/watchlist/domain/repositories/watchlist_repository.dart';

class GetSelectedWatchlistId {
  const GetSelectedWatchlistId(this._repository);

  final WatchlistRepository _repository;

  String? call() => _repository.getSelectedId();
}
