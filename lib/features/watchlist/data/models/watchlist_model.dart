import 'package:trade_app_task/features/watchlist/domain/entities/watchlist.dart';

class WatchlistModel extends Watchlist {
  WatchlistModel({
    required super.id,
    required super.name,
    super.symbols,
  });

  factory WatchlistModel.fromJson(Map<String, dynamic> json) => WatchlistModel(
        id: json['id'] as String,
        name: json['name'] as String,
        symbols: List<String>.from(json['symbols'] as List? ?? const []),
      );

  static Map<String, dynamic> toJson(Watchlist watchlist) => {
        'id': watchlist.id,
        'name': watchlist.name,
        'symbols': watchlist.symbols,
      };
}
