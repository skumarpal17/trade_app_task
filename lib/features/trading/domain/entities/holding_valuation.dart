class HoldingValuation {
  const HoldingValuation({
    required this.symbol,
    required this.quantity,
    required this.averagePricePaise,
    required this.investedPaise,
    required this.ltpPaise,
  });

  final String symbol;
  final int quantity;
  final int averagePricePaise;
  final int investedPaise;
  final int ltpPaise;

  int get currentValuePaise => quantity * ltpPaise;

  int get profitLossPaise => currentValuePaise - investedPaise;

  double get profitLossPercent =>
      investedPaise == 0 ? 0 : profitLossPaise * 100 / investedPaise;

  @override
  bool operator ==(Object other) =>
      other is HoldingValuation &&
      other.symbol == symbol &&
      other.quantity == quantity &&
      other.investedPaise == investedPaise &&
      other.ltpPaise == ltpPaise;

  @override
  int get hashCode => Object.hash(symbol, quantity, investedPaise, ltpPaise);
}
