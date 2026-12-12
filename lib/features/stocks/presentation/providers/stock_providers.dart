import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trade_app_task/features/stocks/data/datasources/stock_mock_datasource.dart';
import 'package:trade_app_task/features/stocks/data/repositories/stock_repository_impl.dart';
import 'package:trade_app_task/features/stocks/domain/entities/stock.dart';
import 'package:trade_app_task/features/stocks/domain/repositories/stock_repository.dart';
import 'package:trade_app_task/features/stocks/domain/usecases/get_stocks.dart';

// Dependency injection: each layer gets the one below it via a provider.
final stockDataSourceProvider = Provider((ref) => const StockMockDataSource());

final stockRepositoryProvider = Provider<StockRepository>(
  (ref) => StockRepositoryImpl(ref.watch(stockDataSourceProvider)),
);

final getStocksProvider = Provider(
  (ref) => GetStocks(ref.watch(stockRepositoryProvider)),
);

final stocksProvider = Provider<List<Stock>>(
  (ref) => ref.watch(getStocksProvider)(),
);