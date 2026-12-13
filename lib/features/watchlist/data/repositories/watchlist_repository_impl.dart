import 'package:trade_app_task/features/watchlist/data/datasources/watchlist_local_datasource.dart';
import 'package:trade_app_task/features/watchlist/data/models/watchlist_model.dart';
import 'package:trade_app_task/features/watchlist/domain/entities/watchlist.dart';
import 'package:trade_app_task/features/watchlist/domain/repositories/watchlist_repository.dart';

class WatchlistRepositoryImpl implements WatchlistRepository {
  const WatchlistRepositoryImpl(this._dataSource);

  final WatchlistLocalDataSource _dataSource;

  @override
  List<Watchlist> getWatchlists() =>
      _dataSource.readWatchlists().map(WatchlistModel.fromJson).toList();

  @override
  Future<void> saveWatchlists(List<Watchlist> watchlists) =>
      _dataSource.writeWatchlists(watchlists.map(WatchlistModel.toJson).toList());

  @override
  String? getSelectedId() => _dataSource.readSelectedId();

  @override
  Future<void> saveSelectedId(String? id) => _dataSource.writeSelectedId(id);
}
