class Stock {
  const Stock({
    required this.symbol,
    required this.name,
    required this.pricePaise,
    required this.previousClosePaise,
  });

  final String symbol;
  final String name;
  final int pricePaise;
  final int previousClosePaise;

  int get changePaise => pricePaise - previousClosePaise;

  double get changePercent =>
      previousClosePaise == 0 ? 0 : changePaise * 100 / previousClosePaise;

  Stock copyWith({int? pricePaise}) => Stock(
        symbol: symbol,
        name: name,
        pricePaise: pricePaise ?? this.pricePaise,
        previousClosePaise: previousClosePaise,
      );
}
