import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trade_app_task/core/storage/shared_prefs_provider.dart';
import 'package:trade_app_task/features/watchlist/data/datasources/watchlist_local_datasource.dart';
import 'package:trade_app_task/features/watchlist/data/repositories/watchlist_repository_impl.dart';
import 'package:trade_app_task/features/watchlist/domain/repositories/watchlist_repository.dart';
import 'package:trade_app_task/features/watchlist/domain/usecases/get_selected_watchlist_id.dart';
import 'package:trade_app_task/features/watchlist/domain/usecases/get_watchlists.dart';
import 'package:trade_app_task/features/watchlist/domain/usecases/save_selected_watchlist_id.dart';
import 'package:trade_app_task/features/watchlist/domain/usecases/save_watchlists.dart';

final watchlistLocalDataSourceProvider = Provider(
  (ref) => WatchlistLocalDataSource(ref.watch(sharedPreferencesProvider)),
);

final watchlistRepositoryProvider = Provider<WatchlistRepository>(
  (ref) => WatchlistRepositoryImpl(ref.watch(watchlistLocalDataSourceProvider)),
);

final getWatchlistsProvider = Provider(
  (ref) => GetWatchlists(ref.watch(watchlistRepositoryProvider)),
);

final saveWatchlistsProvider = Provider(
  (ref) => SaveWatchlists(ref.watch(watchlistRepositoryProvider)),
);

final getSelectedWatchlistIdProvider = Provider(
  (ref) => GetSelectedWatchlistId(ref.watch(watchlistRepositoryProvider)),
);

final saveSelectedWatchlistIdProvider = Provider(
  (ref) => SaveSelectedWatchlistId(ref.watch(watchlistRepositoryProvider)),
);
