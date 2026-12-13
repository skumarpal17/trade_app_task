import 'package:trade_app_task/features/watchlist/domain/repositories/watchlist_repository.dart';

class SaveSelectedWatchlistId {
  const SaveSelectedWatchlistId(this._repository);

  final WatchlistRepository _repository;

  Future<void> call(String? id) => _repository.saveSelectedId(id);
}
