import 'package:trade_app_task/core/market_data/domain/entities/stock.dart';

class StockModel extends Stock {
  const StockModel({
    required super.symbol,
    required super.name,
    required super.pricePaise,
    required super.previousClosePaise,
  });

  factory StockModel.fromJson(Map<String, dynamic> json) => StockModel(
        symbol: json['symbol'] as String,
        name: json['name'] as String,
        pricePaise: json['price'] as int,
        previousClosePaise: json['prevClose'] as int,
      );
}
